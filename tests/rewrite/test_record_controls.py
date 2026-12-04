#!/usr/bin/env python3
"""Build defective support copies and require shipped record tests to detect them."""
import argparse
import json
import os
import subprocess
import sys
from pathlib import Path
from test_native import ROOT, digest, write_json


CONTROLS = {
    "stale-generation": ("Scheduler.cpp", "stale-record",
        [("for(size_t i=0;i<ids.size();++i)if(!(a.generations.at(a.active[i])->command.id==ids[i]))return false;",
          "for(size_t i=0;i<ids.size();++i) { const auto& current=a.generations.at(a.active[i])->command.id; "
          "if(current.binding!=ids[i].binding || current.admission!=ids[i].admission)return false; }")],
        "stale generation retired the current record request"),
    "communication-alarm": ("DeviceSupport.cpp", "alarms",
                            [("context.alarm=result.outcome==ipc::Outcome::NativeFailure && !transport ?",
                              "context.alarm=result.outcome==ipc::Outcome::NativeFailure ?")],
                            "native timeout communication alarm mismatch: Records_TimeoutAi"),
    "precision": ("Conversion.cpp", "edges",
                  [("require(exactInteger(number, digits));", "(void)digits;")],
                  "record alarm outcome mismatch: Records_WideDouble"),
    "capacity": ("Conversion.cpp", "edges",
                 [("require(bytes.size() <= dataCapacity);", "(void)dataCapacity;"),
                  ("bytes.data()), bytes.size());",
                   "bytes.data()), bytes.size() > dataCapacity ? dataCapacity : bytes.size());")],
                 "record alarm outcome mismatch: Records_Text"),
    "ties": ("Conversion.cpp", "baseline",
             [("(quotient & 1)", "((quotient + 1) & 1)")],
             "ao binary32 wire tie did not select even neighbor"),
    "ambient-rounding": ("Conversion.cpp", "edges",
                         [("const float rounded = roundBinary32(number);", "const float rounded = static_cast<float>(number);")],
                         "actual binary32 SET/GET disagreed with specified IEEE bits"),
    "callback-retry": ("Request.cpp", "baseline",
                       [("if(callbackRequest(&context.callback)) {\n            context.callbackState=CallbackState::Pending;",
                         "if(callbackRequest(&context.callback)) {\n            context.callbackState=CallbackState::Inert;")],
                       "full callback queue lost or prematurely consumed terminal"),
    "terminal-release": ("Request.cpp", "baseline",
                         [("if(context.terminal.result)context.owner->release(context.terminal.id);",
                           "(void)context.terminal.result;")],
                         "native retirement did not settle: Records_Ai"),
}


# Admission-behind-retirement controls: each alters Scheduler.cpp and must fail a named real-path cell
# that passes on the unmodified products. Kinds: "component" runs one SchedulerTest cell, "qualification"
# one qualification case, "record" one record runner case; "check" names the runner check that must fail.
EXPIRE_QUEUED = "auto id=*it; auto& g=*a.generations.at(id);"
STOP_QUEUED = "for(auto id:a.queue) { auto& g=*a.generations.at(id); select(g,ipc::Outcome::Stopping);"
BINDING_LOOKUP = [(EXPIRE_QUEUED, "auto id=*it; auto& g=*a.generations.lower_bound(Key(id.first,0))->second;"),
                  (STOP_QUEUED, "for(auto id:a.queue) { auto& g=*a.generations.lower_bound(Key(id.first,0))->second; select(g,ipc::Outcome::Stopping);")]
# Controls that alter a source file other than Scheduler.cpp.
D7_SOURCES = {"report-never-sent-miscounted": "Runtime.cpp", "rebuild-reuses-scheduler": "Runtime.cpp",
              "never-sent-message-always": "DeviceSupport.cpp", "never-sent-message-absent": "DeviceSupport.cpp",
              "never-sent-message-any-outcome": "DeviceSupport.cpp", "never-sent-message-not-reset": "Request.cpp",
              "waveform-busy-held": "DeviceSupport.cpp", "drain-without-retry": "Request.cpp", "detach-always-allowed": "Request.cpp",
              "detach-allowed-when-idle": "Request.cpp", "stop-permits-detach": "Runtime.cpp",
              "detach-allowed-while-pending": "Request.cpp", "refused-detach-raises-alarm": "DeviceSupport.cpp",
              "refused-detach-perturbs-active-handle": "Request.cpp", "entry-reported-open-after-stop": "Request.cpp", "detach-reported-allowed-after-stop": "Request.cpp", "drain-always-failed": "Request.cpp", "refused-detach-toggles-active-handle": "Request.cpp", "refused-detach-toggles-idle-handle": "Request.cpp", "refused-detach-perturbs-stopped-handle": "Request.cpp", "refused-detach-perturbs-pending-handle": "Request.cpp", "completion-counted-twice": "Request.cpp",
              "retried-completion-leaves-record-active": "Request.cpp", "refusal-releases-record": "Request.cpp",
              "refusal-releases-record-with-alarm": "Request.cpp"}
D7_CONTROLS = {
    "per-handle-bound": ("component", "admission-behind-retirement", None,
                         [("require(existing<=1 && consumed); behind.push_back(existing==1);",
                           "(void)consumed; behind.push_back(existing==1);")]),
    "early-release": ("component", "admission-behind-retirement", None,
                      [("if(g.consumed && g.retired) {", "if(g.consumed) {")]),
    "uncharged-successor": ("component", "admission-behind-retirement", None,
                            [("a.queue.swap(queue); a.count+=ids.size(); a.bytes+=total;",
                              "a.queue.swap(queue); if(!behind[0]) { a.count+=ids.size(); a.bytes+=total; }")]),
    "binding-lookup-component": ("component", "two-generation-lifecycle", None, BINDING_LOOKUP),
    "binding-lookup-qualification": ("qualification", "behind-retirement", None, BINDING_LOOKUP),
    "binding-lookup-record": ("record", "stop-queued", "queued-successor-completes-stopping-once", BINDING_LOOKUP),
    "queued-deadline-restart": ("record", "deadline-queue", "below-threshold-queued-generation-not-sent",
                                [("if(g.command.deadline>nowUs) { ++it; continue; }",
                                  "if(g.command.deadline>nowUs || g.behind) { ++it; continue; }"),
                                 ("if(initial.command.deadline<=nowUs)return d;",
                                  "if(initial.command.deadline<=nowUs && !initial.behind)return d;"),
                                 ("if(g.command.deadline<=nowUs || !compatible(first.first,id.first,initial,g)",
                                  "if((g.command.deadline<=nowUs && !g.behind) || !compatible(first.first,id.first,initial,g)"),
                                 ("for(auto id:a.active) { a.generations.at(id)->active=true;",
                                  "for(auto id:a.active) { auto& moved=*a.generations.at(id); if(moved.behind && moved.command.deadline<=nowUs)moved.command.deadline=ipc::add(nowUs,1000000); moved.active=true;")]),
    "admission-burst-gap-inclusive": ("component", "admission-bursts", None,
                                      [("nowUs-a.lastAdmissionUs<BurstGapUs", "nowUs-a.lastAdmissionUs<=BurstGapUs")]),
    "admission-burst-span-from-last": ("component", "admission-bursts", None,
                                       [("nowUs-a.burstStartUs", "nowUs-a.lastAdmissionUs")]),
    "admission-gap-keeps-last": ("component", "admission-bursts", None,
                                 [("a.burstGapMaxUs=std::max(a.burstGapMaxUs,nowUs-a.lastAdmissionUs);",
                                   "a.burstGapMaxUs=nowUs-a.lastAdmissionUs;")]),
    "group-hold-omitted": ("component", "group-hold", None,
                          [('if(release && nowUs<release)return d;', 'if(false && release && nowUs<release)return d;')]),
    "group-quiet-gap-ignored": ("component", "group-hold", None,
                               [('return std::min(ipc::add(latest,QuietGapUs),ipc::add(first.admittedUs,HoldBoundUs));', 'return ipc::add(first.admittedUs,HoldBoundUs);')]),
    "group-bound-ignored": ("component", "group-hold-bound", None,
                           [('return std::min(ipc::add(latest,QuietGapUs),ipc::add(first.admittedUs,HoldBoundUs));', 'return ipc::add(latest,QuietGapUs);')]),
    "group-whole-counts-records": ("component", "group-caps", None,
                                  [('bindings.insert(handles.at(id.first).binding->definition().id);', 'bindings.insert(std::to_string(id.first)+"/"+std::to_string(id.second));')]),
    "group-put-back-held": ("component", "group-hold", None,
                           [('if(group.empty() || declared.at(group)<=1 || first.recovered)return 0;', 'if(group.empty() || declared.at(group)<=1)return 0;')]),
    "group-other-group-joins": ("component", "group-batches", None,
                               [('if(left || right)return left && right && groupOf(first)==groupOf(following);', 'if(left || right)return left && right;')]),
    "group-deadlines-must-match": ("component", "group-batches", None,
                                  [('if(left || right)return left && right && groupOf(first)==groupOf(following);', 'if(left || right)return left && right && groupOf(first)==groupOf(following) && a.command.deadline==b.command.deadline;')]),
    "group-deadline-not-shared": ("component", "group-batches", None,
                                 [('for(auto& c:d.commands) { c.deadline=earliest; a.generations.at(key(c.id))->command.deadline=earliest; }', '(void)earliest;')]),
    "ungrouped-equal-deadlines-split": ("component", "group-batches", None,
                                       [('    return a.command.deadline==b.command.deadline;\n}\nuint64_t Scheduler::holdLocked', '    return false;\n}\nuint64_t Scheduler::holdLocked')]),
    "group-of-one-grouped": ("component", "group-batches", None,
                             [('const auto grouped=[&](uint64_t handle){ const auto& name=groupOf(handle); return !name.empty() && declared.at(name)>1; };',
                               'const auto grouped=[&](uint64_t handle){ const auto& name=groupOf(handle); return !name.empty(); };')]),
    "group-deadline-not-shared-wire": ("qualification", "group-expiry", None,
                                       [("for(auto& c:d.commands) { c.deadline=earliest; a.generations.at(key(c.id))->command.deadline=earliest; }",
                                         "(void)earliest;")]),
    "group-hold-omitted-wire": ("qualification", "group-batch", None,
                                [("if(release && nowUs<release)return d;", "if(false && release && nowUs<release)return d;")]),
    "stop-one-generation": ("record", "stop-queued", "queued-successor-completes-stopping-once", [BINDING_LOOKUP[1]]),
    "grace-native-failure": ("component", "grace-outcomes", None,
                             [("const bool answered=g.selected && (g.result.outcome==ipc::Outcome::Complete || g.result.outcome==ipc::Outcome::NativeFailure);",
                               "const bool answered=g.selected && g.result.outcome==ipc::Outcome::Complete;")]),
    "grace-all-outcomes": ("component", "grace-exclusion", None,
                           [("const bool answered=g.selected && (g.result.outcome==ipc::Outcome::Complete || g.result.outcome==ipc::Outcome::NativeFailure);",
                             "const bool answered=g.selected;")]),
    "grace-channel-failure": ("component", "grace-exclusion", None,
                              [("const bool answered=g.selected && (g.result.outcome==ipc::Outcome::Complete || g.result.outcome==ipc::Outcome::NativeFailure);",
                                "const bool answered=g.selected && (g.result.outcome==ipc::Outcome::Complete || g.result.outcome==ipc::Outcome::NativeFailure || g.result.outcome==ipc::Outcome::ChannelFailure);")]),
    "grace-worker-failure": ("component", "grace-exclusion", None,
                             [("const bool answered=g.selected && (g.result.outcome==ipc::Outcome::Complete || g.result.outcome==ipc::Outcome::NativeFailure);",
                               "const bool answered=g.selected && (g.result.outcome==ipc::Outcome::Complete || g.result.outcome==ipc::Outcome::NativeFailure || g.result.outcome==ipc::Outcome::WorkerFailure);")]),
    "grace-stopping": ("component", "grace-exclusion", None,
                       [("const bool answered=g.selected && (g.result.outcome==ipc::Outcome::Complete || g.result.outcome==ipc::Outcome::NativeFailure);",
                         "const bool answered=g.selected && (g.result.outcome==ipc::Outcome::Complete || g.result.outcome==ipc::Outcome::NativeFailure || g.result.outcome==ipc::Outcome::Stopping);")]),
    "never-sent-overcount": ("component", "behind-classification", None,
                             [("if(!g.selected && g.behind)++a.behindNeverSent;", "if(!g.selected)++a.behindNeverSent;")]),
    "behind-flag-always": ("component", "behind-classification", None,
                           [("g->behind=behind[index];", "g->behind=true;")]),
    "take-without-identity": ("component", "take-identity", None,
                              [("if(it==a.generations.end() || !(it->second->command.id==terminal) || !it->second->selected ||",
                                "if(it==a.generations.end() || !it->second->selected ||")]),
    "never-sent-message-always": ("record", "deadline-queue", "sent-deadline-without-never-sent-message",
                                 [('if(result.outcome==ipc::Outcome::Deadline && !context.terminal.sent)context.message="deadline before send";',
                                   'if(result.outcome==ipc::Outcome::Deadline)context.message="deadline before send";')]),
    "never-sent-message-any-outcome": ("record", "stop-queued", "stopping-successor-has-no-never-sent-message",
                                      [('if(result.outcome==ipc::Outcome::Deadline && !context.terminal.sent)context.message="deadline before send";',
                                        'if(!context.terminal.sent)context.message="deadline before send";')]),
    "never-sent-message-not-reset": ("record", "deadline-queue", "followup-after-never-sent-has-no-stale-message",
                                    [("context.alarm=0; context.message=nullptr;", "context.alarm=0;")]),
    "report-never-sent-miscounted": ("record", "deadline-queue", "queue-report-counters",
                                    [("(unsigned long long)queue.behindNeverSent);", "(unsigned long long)queue.behindAdmitted);")]),
    "queued-deadline-extended": ("record", "deadline-queue", "put-to-dispatch-within-late-application-bound",
                                 [("g->command.deadline=deadline;",
                                   "g->command.deadline=behind[index]?ipc::add(deadline,5000000):deadline;")]),
    "rebuild-reuses-scheduler": ("record", "rebuild", "rebuild-second-activation-new-worker",
                                 [("if(scheduler && scheduler->activationId()==activation && scheduler->configurationRevision()==config.revision)return;",
                                   "if(scheduler && scheduler->configurationRevision()==config.revision)return;")]),
    "never-sent-message-absent": ("record", "deadline-queue", "below-threshold-never-sent-message",
                                  [('if(result.outcome==ipc::Outcome::Deadline && !context.terminal.sent)context.message="deadline before send";', "")]),
    "stop-queued-not-selected": ("record", "stop-inflight", "stop-inflight-every-record-completes-with-alarm",
                                 [("for(auto id:a.queue) { auto& g=*a.generations.at(id); select(g,ipc::Outcome::Stopping);",
                                   "for(auto id:a.queue) { auto& g=*a.generations.at(id);")]),
    "waveform-busy-held": ("record", "stop-inflight", "stop-inflight-waveform-busy-clear",
                           [("if(definition.kind==RecordKind::Waveform)as<waveformRecord>(context.record).busy=FALSE;",
                             "if(definition.kind==RecordKind::Waveform)as<waveformRecord>(context.record).busy=TRUE;")]),
    "drain-without-retry": ("record", "stop-enqueue-failed", "release-after-stop-bound-completes-every-record-once",
                            [("        ServiceOutcome outcome;\n        do { outcome=service(); } while(outcome.more);\n",
                             "        ServiceOutcome outcome;\n")]),
    "detach-always-allowed": ("record", "live-detach", "live-replacement-refused-while-request-in-flight",
                              [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)",
                                "    if(context.record && context.record->dpvt==&context)")]),
    "detach-allowed-when-idle": ("record", "live-detach", "live-replacement-refused-idle-and-after-operator-stop",
                                 [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)",
                                   "    if(!detachAllowed && context.active)return false;\n    if(context.record && context.record->dpvt==&context)")]),
    "detach-allowed-while-pending": ("record", "live-detach", "live-replacement-refused-during-record-drain",
                                     [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)",
                                       "    if(!detachAllowed && context.callbackState!=CallbackState::Pending)return false;\n    if(context.record && context.record->dpvt==&context)")]),
    "refused-detach-raises-alarm": ("record", "live-detach", "in-flight-request-completes-once-after-refusal",
                                    [("    return Requests::instance().detach(*static_cast<RecordContext*>(record->dpvt))?0:S_dev_badInpType;",
                                      "    const bool allowed=Requests::instance().detach(*static_cast<RecordContext*>(record->dpvt));\n    if(!allowed)recGblSetSevr(record,LINK_ALARM,INVALID_ALARM);\n    return allowed?0:S_dev_badInpType;")]),
    "refused-detach-perturbs-active-handle": ("record", "live-detach", "live-replacement-refused-while-request-in-flight",
                                              [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)",
                                                "    if(!detachAllowed){ if(context.active)++context.handle; return false; }\n    if(context.record && context.record->dpvt==&context)")]),
    "entry-reported-open-after-stop": ("record", "live-detach", "live-replacement-refused-idle-and-after-operator-stop",
                                       [("result.completions=completions; result.entryOpen=entryOpen;",
                                         "result.completions=completions; result.entryOpen=true;")]),
    "detach-reported-allowed-after-stop": ("record", "live-detach", "live-replacement-refused-idle-and-after-operator-stop",
                                           [("result.drainFailed=drainFailed; result.detachAllowed=detachAllowed;",
                                             "result.drainFailed=drainFailed; result.detachAllowed=!entryOpen;")]),
    "drain-always-failed": ("record", "live-detach", "live-replacement-refused-during-record-drain",
                            [("    if(!drained)drainFailed=true;", "    drainFailed=true;")]),
    "refused-detach-toggles-active-handle": ("record", "live-detach", "live-replacement-refused-during-record-drain",
                                             [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)", "    if(!detachAllowed){ if(context.active)context.handle^=1; return false; }\n    if(context.record && context.record->dpvt==&context)")]),
    "refused-detach-toggles-idle-handle": ("record", "live-detach", "live-replacement-refused-idle-and-after-operator-stop",
                                           [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)", "    if(!detachAllowed){ if(!context.active)context.handle^=1; return false; }\n    if(context.record && context.record->dpvt==&context)")]),
    "refused-detach-perturbs-stopped-handle": ("record", "live-detach", "live-replacement-refused-idle-and-after-operator-stop",
                                               [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)", "    if(!detachAllowed){ if(!context.active && !entryOpen)++context.handle; return false; }\n    if(context.record && context.record->dpvt==&context)")]),
    "refused-detach-perturbs-pending-handle": ("record", "live-detach", "live-replacement-refused-during-record-drain",
                                               [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)", "    if(!detachAllowed){ if(context.callbackState==CallbackState::Pending)++context.handle; return false; }\n    if(context.record && context.record->dpvt==&context)")]),
    "completion-counted-twice": ("record", "live-detach", "in-flight-request-completes-once-after-refusal",
                                 [("    ++completions; ++changes; changed.notify_all();", "    completions+=2; ++changes; changed.notify_all();")]),
    "retried-completion-leaves-record-active": ("record", "live-detach", "live-replacement-refused-during-record-drain",
                                                [("            record->rset->process(record);\n",
                                                  "            record->rset->process(record);\n            if(self.enqueueFailures)record->pact=TRUE;\n")]),
    "refusal-releases-record": ("record", "live-detach", "live-replacement-refused-while-request-in-flight",
                                [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)", "    if(!detachAllowed){ if(context.active && context.record)context.record->pact=FALSE; return false; }\n    if(context.record && context.record->dpvt==&context)")]),
    "refusal-releases-record-with-alarm": ("record", "live-detach", "live-replacement-refused-during-record-drain",
                                           [("    if(!detachAllowed)return false;\n    if(context.record && context.record->dpvt==&context)", "    if(!detachAllowed){ if(context.active && context.record){ context.record->pact=FALSE; context.record->stat=COMM_ALARM; context.record->sevr=INVALID_ALARM; } return false; }\n    if(context.record && context.record->dpvt==&context)")]),
    "stop-permits-detach": ("record", "live-detach", "live-replacement-refused-idle-and-after-operator-stop",
                            [("    epicsThreadMustJoin(target);\n    const bool drained=Requests::instance().drain();\n",
                              "    epicsThreadMustJoin(target);\n    const bool drained=Requests::instance().drain();\n    Requests::instance().permitDetach();\n")]),
    "storage-validation": ("component", "forged-retirement", None,
                           [("for(size_t i=0;i<ids.size();++i)if(!(a.generations.at(a.active[i])->command.id==ids[i]))return false;",
                             "for(size_t i=0;i<ids.size();++i)if(!a.generations.count(key(ids[i])))return false;")]),
}


# Each repeat-detach control targets one field and one observation, including the second refusal.
# Context-record faults also remove the cleanup assertion that would otherwise abort before testdbCleanup;
# they leave the real queue/context destruction intact and never repair the observed pointer.
EMPTY_DETACH = "    if(!record->dpvt)return Requests::instance().attachmentAllowed()?0:S_dev_badInpType;"
FIRST_DETACH = "    return Requests::instance().detach(*static_cast<RecordContext*>(record->dpvt))?0:S_dev_badInpType;"
CONTEXT_CLEANUP_GUARD = [("        require(!context->record);", "        (void)context->record;")]
REPEAT_EXTRA_EDITS = {}
REPEAT_CONTROLS = {}
for label, record_name in (("ai", "Records_TimeoutAi"), ("ao", "Records_TimeoutAo")):
    target = f'std::strcmp(record->name,"{record_name}")==0'
    first_faults = {
        "link": ("DeviceSupport.cpp", "dbGetDevLink(record)->value.instio.string[0]='X';"),
        "link-type": ("DeviceSupport.cpp", "dbGetDevLink(record)->type=CONSTANT;"),
        "dset": ("DeviceSupport.cpp", "record->dset=nullptr;"),
        "dpvt-null": ("Request.cpp", [("if(context.record && context.record->dpvt==&context)context.record->dpvt=nullptr;",
                     f'if(context.record && std::strcmp(context.record->name,"{record_name}")!=0 && '
                     'context.record->dpvt==&context)context.record->dpvt=nullptr;')]),
        "context-record-null": ("Request.cpp", [("    context.record=nullptr;",
                     f'    if(!context.record || std::strcmp(context.record->name,"{record_name}")!=0)context.record=nullptr;')]
                     + CONTEXT_CLEANUP_GUARD),
    }
    for term, (source, fault) in first_faults.items():
        name = f"repeat-first-{label}-{term}"
        if source == "DeviceSupport.cpp":
            edits = [(FIRST_DETACH, "    const bool detached=Requests::instance().detach(*static_cast<RecordContext*>(record->dpvt));\n"
                      f"    if(detached && {target}) {{ {fault} }}\n    return detached?0:S_dev_badInpType;")]
        else:
            edits = [("#include <algorithm>", "#include <algorithm>\n#include <cstring>")] + fault
        REPEAT_CONTROLS[name] = (source, f"repeat-detach-first-{label}-{term}", edits)
    for number in (1, 2):
        for term, fault in {
            "refused": "return -1;",
            "link": "dbGetDevLink(record)->value.instio.string[0]='X';",
            "link-type": "dbGetDevLink(record)->type=CONSTANT;",
            "dset": "record->dset=nullptr;",
            "dpvt-null": "record->dpvt=record;",
            "context-record-null": "saved->record=record;",
            "contexts-retained": "Requests::instance().queuesDestroyed();",
        }.items():
            name = f"repeat-{label}-{number}-{term}"
            save = (f"    static RecordContext* saved=nullptr;\n    if(record->dpvt && {target})"
                    "saved=static_cast<RecordContext*>(record->dpvt);\n") if term == "context-record-null" else ""
            replacement = (save + "    if(!record->dpvt) {\n"
                           f"        if({target}) {{ static unsigned calls=0; if(++calls=={number}) {{ {fault} }} }}\n"
                           "        return Requests::instance().attachmentAllowed()?0:S_dev_badInpType;\n    }")
            REPEAT_CONTROLS[name] = ("DeviceSupport.cpp", f"repeat-detach-{label}-{number}-{term}",
                                     [(EMPTY_DETACH, replacement)])
            if term == "context-record-null":
                REPEAT_EXTRA_EDITS[name] = {"Request.cpp": CONTEXT_CLEANUP_GUARD}
    # A successful del_record can still produce the usual error from add_record while changing link and dset.
    REPEAT_CONTROLS[f"repeat-{label}-empty-accepted"] = ("DeviceSupport.cpp", f"repeat-detach-{label}-1-link",
        [(EMPTY_DETACH, f"    if(!record->dpvt && {target})return 0;\n" + EMPTY_DETACH)])

REPEAT_CONTROLS.update({
    "repeat-release-after-close": ("Register.cpp", "repeat-detach-first-ai-contexts-retained",
        [("    case initHookAfterStopScan:", "    case initHookAfterCloseLinks: snmp3::Requests::instance().queuesDestroyed(); return;\n    case initHookAfterStopScan:")]),
    "repeat-release-after-stop-callback": ("Register.cpp", "repeat-detach-contexts-retained-before-free",
        [('case initHookAfterStopCallback: name = "AfterStopCallback"; break;',
          'case initHookAfterStopCallback: snmp3::Requests::instance().queuesDestroyed(); name = "AfterStopCallback"; break;')]),
    "repeat-release-before-free": ("Register.cpp", "repeat-detach-contexts-retained-before-free",
        [("case initHookBeforeFree: isolatedCleanup=true; snmp3::setStateObserver(nullptr); return;",
          "case initHookBeforeFree: snmp3::Requests::instance().queuesDestroyed(); isolatedCleanup=true;"
          " snmp3::setStateObserver(nullptr); return;")]),
    "repeat-cleanup-retains-contexts": ("Request.cpp", "repeat-detach-cleanup-contexts-zero",
        [("    contexts.clear(); cursor=contexts.end(); visited=0; activation.reset();", "    cursor=contexts.end(); visited=0; activation.reset();")]),
    "repeat-cleanup-not-stopped": ("Runtime.cpp", "repeat-detach-cleanup-stopped",
        [("current.state = drained && (!supervisor || supervisor->reconcile()) ? State::Stopped:State::IncompleteStopped;",
          "current.state = drained && (!supervisor || supervisor->reconcile()) ? State::IncompleteStopped:State::IncompleteStopped;")]),
})
for name, (source, check, edits) in REPEAT_CONTROLS.items():
    D7_SOURCES[name] = source
    D7_CONTROLS[name] = ("record", "repeat-detach", check, edits)



DTYPE_CONTROLS = {
    "dtype-comparison": ("DeviceSupport.cpp", "dtype-idle-refusal", [
        (" || record->dtyp!=context.dtype", "")]),
    "dtype-release": ("Request.cpp", "dtype-retirement-settled", [
        ("if(context.terminal.result)context.owner->release(context.terminal.id);", "(void)context.terminal.result;")]),
    "dtype-dpvt": ("Request.cpp", "dtype-shutdown-dpvt-cleared", [
        ("if(context.record && context.record->dpvt==&context)context.record->dpvt=nullptr;", "(void)context.record;")]),
    "dtype-record": ("Request.cpp", "dtype-shutdown-record-cleared", [
        ("    context.record=nullptr;", "    (void)context.record;")] + CONTEXT_CLEANUP_GUARD),
}
for name, (source, check, edits) in DTYPE_CONTROLS.items():
    D7_SOURCES[name] = source
    D7_CONTROLS[name] = ("record", "live-dtype", check, edits)


SUPPORT_CONTROLS = {
    "support-permission": ("Request.cpp", "idle", "support-idle-refusal", [
        ("    if(!detachAllowed)return false;", "    // Qualification fault: detach permission is ignored.")]),
    "support-empty": ("DeviceSupport.cpp", "after-close", "support-after-close-refusal", [
        (EMPTY_DETACH, "    if(!record->dpvt)return 0;")]),
    "support-add": ("DeviceSupport.cpp", "before-close", "support-return-to-snmp3-refused", [
        ("Requests::instance().attachmentAllowed() && !record->dpvt ? 0:S_dev_badInpType", "!record->dpvt ? 0:S_dev_badInpType")]),
}
for name, (source, mode, check, edits) in SUPPORT_CONTROLS.items():
    D7_SOURCES[name] = source
    D7_CONTROLS[name] = ("record", "support-transition", check, edits)


# Worker sources a control may alter, and the products each one rebuilds.
NATIVE_SOURCES = {"WorkerMain.cpp": ("snmp3Worker",), "Worker.cpp": ("libsnmp3Native.so", "snmp3Worker")}

# Wake and timer controls: each removes one rule of the readiness-driven servicing loop and must fail the
# real-path cell that passes on the unmodified products.
WAKE_CONTROLS = {
    "group-hold-timer-omitted": ("Supervisor.cpp", "qualification", "group-batch", None, [
        ("            if(release)timer=std::min(timer,release);\n", "")]),
    "group-hold-timer-busy": ("Supervisor.cpp", "qualification", "group-timer", None, [
        ("if(a.status.pid && a.status.ready && !a.origin && !stopping && !a.status.batch) {",
         "if(a.status.pid && a.status.ready && !a.origin && !stopping) {")]),
    "grace-timer-omitted": ("Supervisor.cpp", "qualification", "ipc-hold-retired", None, [
        ("timer=std::min(timer,scheduler->earliestAction(a.status.address,!a.origin));",
         "timer=std::min(timer,scheduler->earliestDeadline(a.status.address));")]),
    "grace-offered-after-containment": ("Supervisor.cpp", "qualification", "ipc-hold-retired", None, [
        ("scheduler->earliestAction(a.status.address,!a.origin)", "scheduler->earliestAction(a.status.address,true)")]),
    "next-wake-without-poll": ("Supervisor.cpp", "qualification", "timers", None, [
        ("return std::min(nextTimer(),nextPoll(now));", "return nextTimer();")]),
    "partial-timer-omitted": ("Supervisor.cpp", "qualification", "ipc-partial-timeout", None, [
        ("        if(a.status.pid && a.channel && a.channel->partial())\n"
         "            timer=std::min(timer,ipc::add(a.channel->partialOrigin(),a.status.ready ? 1000000u:5000000u));\n", "")]),
    "reap-poll-uniform": ("Supervisor.cpp", "qualification", "timers", None, [
        ("ipc::add(now,a.origin ? ReapPollUs:ReapBackstopUs)", "ipc::add(now,ReapBackstopUs)")]),
    "reap-backstop-omitted": ("Supervisor.cpp", "qualification", "timers", None, [
        ("ipc::add(now,a.origin ? ReapPollUs:ReapBackstopUs)", "ipc::add(now,a.origin ? ReapPollUs:UINT64_MAX/4)")]),
    "write-readiness-omitted": ("Supervisor.cpp", "qualification", "ipc-full-channel", None, [
        ("result.push_back({a.channel->descriptor(),a.channel->writing()});",
         "result.push_back({a.channel->descriptor(),false});")]),
}
WAKE_CONTROLS.update({
    "worker-bootstrap-limit-omitted": ("WorkerMain.cpp", "qualification", "ipc-withhold-bootstrap", None, [
        ("    if(!initialized)timer=ipc::add(startedAt,5000000);\n", "")]),
    "worker-partial-limit-omitted": ("WorkerMain.cpp", "qualification", "ipc-stall-batch", None, [
        ("    if(channel.partial())timer=std::min(timer,ipc::add(channel.partialOrigin(),initialized ? 1000000u:5000000u));\n", "")]),
    "worker-deadline-timer-omitted": ("WorkerMain.cpp", "qualification", "ipc-hold-close", None, [
        ("    if(activeBatch && !resultReady)timer=std::min(timer,deadline);\n", "")]),
    "worker-write-readiness-omitted": ("WorkerMain.cpp", "qualification", "ipc-bulk", None, [
        ("channel.descriptor(),channel.writing());", "channel.descriptor(),false);")]),
    "worker-output-reentry-omitted": ("WorkerMain.cpp", "qualification", "ipc-forward", None, [
        ("            while(output()) {}\n", "            output();\n")]),
    "worker-library-timer-omitted": ("Worker.cpp", "qualification", "native-retransmit", None, [
        ("            if (timer < waitUs) waitUs = timer;\n", "")]),
    "worker-block-carried-over": ("Worker.cpp", "qualification", "native-multisession", None, [
        ("    std::vector<std::shared_ptr<Session>> active;\n    for (auto& entry : sessions) {\n",
         "    std::vector<std::shared_ptr<Session>> active;\n    timeval timeout = {0, 0};\n    int block = 1;\n    for (auto& entry : sessions) {\n"),
        ("        timeval timeout = {0, 0};\n        int block = 1;\n        snmp_sess_select_info2(session->handle, &count, &readable, &timeout, &block);\n"
         "        if (!block) {\n            const uint64_t timer = uint64_t(timeout.tv_sec) * 1000000 + uint64_t(timeout.tv_usec);\n"
         "            if (timer < waitUs) waitUs = timer;\n        }\n",
         "        snmp_sess_select_info2(session->handle, &count, &readable, &timeout, &block);\n"),
        ("    if (channel >= 0) {\n        NETSNMP_LARGE_FD_SET(channel, &readable);\n",
         "    if (!block) {\n        const uint64_t timer = uint64_t(timeout.tv_sec) * 1000000 + uint64_t(timeout.tv_usec);\n"
         "        if (timer < waitUs) waitUs = timer;\n    }\n    if (channel >= 0) {\n        NETSNMP_LARGE_FD_SET(channel, &readable);\n")]),
    "worker-idle-report-timer-omitted": ("WorkerMain.cpp", "record", "wake-loop", "worker-idle-iterations-within-bound", [
        ("    if(idleReportAt!=UINT64_MAX)timer=std::min(timer,idleReportAt);\n", "")]),
    "worker-idle-spins": ("WorkerMain.cpp", "record", "wake-loop", "worker-idle-iterations-within-bound", [
        ("    if(idleReportAt!=UINT64_MAX)timer=std::min(timer,idleReportAt);\n",
         "    if(idleReportAt!=UINT64_MAX)timer=0;\n")]),
    "worker-channel-read-omitted": ("Worker.cpp", "qualification", "ipc-forward", None, [
        ("        NETSNMP_LARGE_FD_SET(channel, &readable);\n", "")]),
    "retry-timer-omitted": ("Runtime.cpp", "record", "stop-enqueue-failed", "enqueue-retry-passes-on-timer-without-spinning", [
        ("self.pause(std::min(self.supervisor->nextWake(after),outcome.timerUs),outcome.retry,UINT64_MAX);",
         "self.pause(std::min(self.supervisor->nextWake(after),outcome.timerUs),false,UINT64_MAX);")]),
    "stale-wake-kept": ("Runtime.cpp", "lifecycle", "module", None, [
        ("        ready.tryWait();\n        wake.clear();\n", "        ready.tryWait();\n"),
        ("        for(;;) {\n            self.wake.clear();\n            { epicsGuard<epicsMutex> state(self.stateMutex); if(self.current.state!=State::Running)break; }",
         "        for(;;) {\n            { epicsGuard<epicsMutex> state(self.stateMutex); if(self.current.state!=State::Running)break; }"),
        ("try { self.pause(UINT64_MAX,false,UINT64_MAX); } catch(...) { break; }",
         "try { self.pause(UINT64_MAX,false,UINT64_MAX); } catch(...) { break; } break;")]),
    "channel-pollin-omitted": ("Runtime.cpp", "record", "wake-loop", "single-read-completes-without-waiting-for-the-poll", [
        ("entry.fd=channel.fd; entry.events=POLLIN|(channel.write ? POLLOUT:0); set.push_back(entry);",
         "entry.fd=channel.fd; entry.events=(channel.write ? POLLOUT:0); set.push_back(entry);")]),
    "admit-signal-omitted": ("Runtime.cpp", "record", "wake-loop", "single-read-completes-without-waiting-for-the-poll", [
        ("auto admitted=owner->admit(handles,payload,budgetMs,monotonicUs()); wake.signal(); return admitted;",
         "auto admitted=owner->admit(handles,payload,budgetMs,monotonicUs()); return admitted;")]),
    "retry-spins": ("Runtime.cpp", "record", "stop-enqueue-failed", "enqueue-retry-passes-on-timer-without-spinning", [
        ("if(retry)wait=std::min<uint64_t>(wait,ServiceRetryUs);", "if(retry)wait=0;")]),
    "stop-notifier-omitted": ("Scheduler.cpp", "record", "stop-enqueue-failed", "release-settles-stop-without-waiting-for-bound", [
        ("notify=!accepting && notifier;", "notify=false;")]),
    "more-omitted": ("Request.cpp", "record", "wake-loop", "burst-of-contexts-handed-over-in-one-wake", [
        ("    if(visited>=contexts.size())visited=0;\n    else outcome.more=true;",
         "    if(visited>=contexts.size())visited=0;\n    else outcome.more=false;")]),
    "channel-readiness-omitted": ("Runtime.cpp", "record", "wake-loop", "hung-up-channel-reaps-at-once-without-spinning", [
        ("    if(supervisor)for(const auto& channel:supervisor->descriptors()) {\n"
         "        entry.fd=channel.fd; entry.events=POLLIN|(channel.write ? POLLOUT:0); set.push_back(entry);\n    }\n", "")]),
    "poll-spins": ("Supervisor.cpp", "record", "wake-loop", "idle-service-passes-within-bound", [
        ("if(a.status.pid)timer=std::min(timer,ipc::add(now,a.origin ? ReapPollUs:ReapBackstopUs));",
         "if(a.status.pid)timer=std::min(timer,now);")]),
    "drain-ignores-wake": ("Request.cpp", "record", "stop-enqueue-failed", "drain-returns-on-completion-wake", [
        ("changed.wait_for(wait,std::chrono::microseconds(outcome.retry ? ServiceRetryUs:DrainWaitUs),[&]{ return changes!=seen; });",
         "wait.unlock(); epicsThreadSleep(1.0); wait.lock();")]),
})
for name, (source, kind, cell, check, edits) in WAKE_CONTROLS.items():
    D7_SOURCES[name] = source
    D7_CONTROLS[name] = (kind, cell, check, edits)


def support_completed(outcome, mode):
    required = ("support-events", "support-" + mode + "-fixture", "support-" + mode + "-base-validation",
                "support-" + mode + "-storage-lifetime", "support-" + mode + "-cleanup", "support-" + mode + "-stop",
                "support-" + mode + "-wire", "support-" + mode + "-captured-SET", "records-" + mode + ":return",
                "sanitizer-diagnostics-absent", "secret-sentinels-absent", "IOC-native-free",
                "support-response-delay:normal-stop", "agent-ipv4-1:normal-stop")
    return (not outcome["aborted"] and not outcome["forced_cleanup"] and
            all(unique_check(outcome, name, True) for name in required))


def dtype_completed(outcome):
    required = ("dtype-events", "dtype-storage-lifetime", "sanitizer-diagnostics-absent", "secret-sentinels-absent",
                "IOC-native-free", "dtype-response-delay:normal-stop", "agent-ipv4-1:normal-stop",
                "dtype-shutdown-window", "dtype-active-ai-active-window", "dtype-active-ao-active-window",
                "dtype-restored-ai-active-window", "dtype-restored-ao-active-window",
                "dtype-active-external-delay-window", "dtype-restored-external-delay-window")
    required += tuple("records-" + mode + ":return" for mode in ("idle", "active", "restored", "shutdown"))
    return (not outcome["aborted"] and not outcome["forced_cleanup"] and
            all(unique_check(outcome, name, True) for name in required))


def run_cell(kind, cell, products, output, sanitizers=True, support_mode=None):
    # Executes one real-path cell against a product directory and returns its observable outcome.
    output.mkdir(mode=0o700, exist_ok=True)
    if kind == "component":
        argv = [str(products / "snmp3SchedulerTest"), cell]
    elif kind == "lifecycle":
        argv = [str(products / "snmp3LifecycleTest"), cell]
    elif kind == "qualification":
        argv = [sys.executable, str(ROOT / "tests/rewrite/test_qualification.py"), "--cases", cell,
                "--products", str(products), "--output", str(output / "run")] + (["--sanitizers"] if sanitizers else [])
    else:
        argv = [sys.executable, str(ROOT / "tests/rewrite/test_records.py"), "--case", cell,
                "--products", str(products), "--output", str(output / "run")] + (["--sanitizers"] if sanitizers else [])
    if support_mode is not None:
        argv += ["--support-mode", support_mode]
    environment = dict(os.environ, ASAN_OPTIONS="detect_leaks=0:abort_on_error=1",
                       UBSAN_OPTIONS="halt_on_error=1:print_stacktrace=1")
    with (output / "cell.stdout").open("xb") as stdout, (output / "cell.stderr").open("xb") as stderr:
        child = subprocess.Popen(argv, stdout=stdout, stderr=stderr, env=environment)
        code = waited(child, 900)
    failed = []
    checks = []
    loaded_libraries = {}
    aborted = False
    results = output / "run" / "results.json"
    if results.exists():
        data = json.loads(results.read_text())
        checks = data.get("checks", [])
        loaded_libraries = data.get("loaded_libraries", {})
        failed = [check["name"] for check in data.get("checks", []) if not check["passed"]]
        aborted = bool(data.get("aborted"))
        for nested in sorted((output / "run").glob("*/results.json")):
            nested_data = json.loads(nested.read_text())
            failed += [check["name"] for check in nested_data.get("checks", []) if not check["passed"]]
            aborted = aborted or bool(nested_data.get("aborted"))
    # Repeat-detach also requires every external fixture to exit without forced cleanup.
    receipt_pattern = "*.receipt.json" if cell in ("repeat-detach", "live-dtype", "support-transition") else "records*.receipt.json"
    forced = any(json.loads(receipt.read_text()).get("forced_cleanup")
                 for receipt in sorted((output / "run").glob(receipt_pattern)))
    observations = output / "run" / "record-observations.json"
    stop_events = {"stop-queued": "stop_queued", "stop-inflight": "stop_inflight", "stop-enqueue-failed": "stop_enqueue_failed",
                   "stop-downstream": "stop_downstream", "live-detach": "live_detach", "repeat-detach": "repeat_detach", "live-dtype": "dtype", "support-transition": "support"}
    observed = kind != "record" or cell not in stop_events or (observations.exists() and any(
        event.get("event") == stop_events[cell] for event in json.loads(observations.read_text())))
    return {"argv": argv, "returncode": code, "pid": child.pid, "child_reaped": True, "failed_checks": failed,
            "aborted": aborted, "forced_cleanup": forced, "observed": observed,
            "checks": checks, "loaded_libraries": loaded_libraries,
            "stderr_tail": (output / "cell.stderr").read_text()[-400:]}


def detected(outcome, check):
    # A control is detected when its cell fails without aborting, forced cleanup or a missing stop event;
    # a named check must be among the failed checks.
    return (outcome["returncode"] != 0 and not outcome["aborted"] and not outcome["forced_cleanup"] and
            outcome["observed"] and (check is None or check in outcome["failed_checks"]))


def compile_product(job, original_products, products, source, replacement, output, extra=None):
    argv = ["-L" + str(products) if arg == "-L" + str(original_products) else arg for arg in job["argv"]]
    argv = [str(replacement) if arg == str(source) else arg for arg in argv]
    argv = [(extra or {}).get(arg, arg) for arg in argv]
    product = products / Path(job["argv"][-1]).name
    argv[-1] = str(product)
    with (output / (product.name + ".build.stdout")).open("xb") as stdout:
        with (output / (product.name + ".build.stderr")).open("xb") as stderr:
            child = subprocess.Popen(argv, stdout=stdout, stderr=stderr)
            code = waited(child, 120)
    inputs = [Path(arg) for arg in argv if arg.endswith(".cpp")]
    inputs += list((ROOT / "snmp3App/src").glob("*.h"))
    receipt = {"argv": argv, "returncode": code, "pid": child.pid, "child_reaped": True,
               "inputs": {str(path): digest(path) for path in sorted(inputs)}}
    if code == 0:
        receipt["product_sha256"] = digest(product)
    write_json(output / (product.name + ".build.json"), receipt)
    if code:
        raise RuntimeError("control build failed")
    return product


def waited(child, timeout):
    try:
        return child.wait(timeout=timeout)
    except subprocess.TimeoutExpired:
        child.kill()
        child.wait()
        raise


def resolved_support(executable):
    # Library path the dynamic loader resolves for libsnmp3.so from the given executable.
    listing = subprocess.run(["ldd", str(executable)], capture_output=True, text=True, check=True).stdout
    for line in listing.splitlines():
        if line.strip().startswith("libsnmp3.so"):
            return line.split("=>", 1)[1].split("(", 1)[0].strip()
    return ""


def main_d7(args, jobs, output):
    selected = {Path(job["argv"][-1]).name: job for job in jobs}
    original_products = Path(selected["libsnmp3.so"]["argv"][-1]).parent
    tests = {"component": "snmp3SchedulerTest", "qualification": "snmp3QualificationTest", "record": "snmp3RecordTest",
             "lifecycle": "snmp3LifecycleTest"}
    references = {}
    for name in args.d7_controls:
        kind, cell, check, _ = D7_CONTROLS[name]
        mode = SUPPORT_CONTROLS[name][1] if name in SUPPORT_CONTROLS else None
        key = (kind, cell, mode) if mode else (kind, cell)
        if key not in references:
            outcome = run_cell(kind, cell, original_products,
                               output / ("reference-" + kind + "-" + cell + ("-" + mode if mode else "")), support_mode=mode)
            references[key] = outcome
        # The reference must pass the very cell or named check the control has to fail; other checks of
        # the same case may fail for unrelated pending work.
        reference = references[key]
        reference.setdefault("passed_for", {})[name] = (not reference["aborted"] and not reference["forced_cleanup"] and
                                                        reference["observed"]) and (
            reference["returncode"] == 0 if check is None else check not in reference["failed_checks"])
        if cell in ("repeat-detach", "live-dtype", "support-transition"):
            matched = [row for row in reference["checks"] if row.get("name") == check]
            reference["passed_for"][name] = (reference["passed_for"][name] and reference["returncode"] == 0 and
                                             len(matched) == 1 and matched[0].get("passed") is True)
    results = []
    for name in args.d7_controls:
        kind, cell, check, edits = D7_CONTROLS[name]
        item = output / name
        item.mkdir(mode=0o700)
        products = item / "products"
        products.mkdir(mode=0o700)
        source_name = D7_SOURCES.get(name, "Scheduler.cpp")
        native_products = NATIVE_SOURCES.get(source_name, ())
        source = ROOT / ("snmp3App/native" if native_products else "snmp3App/src") / source_name
        text = source.read_text()
        for old, new in edits:
            if text.count(old) != 1:
                raise RuntimeError("control source anchor is not unique")
            text = text.replace(old, new)
        replacement = item / source.name
        replacement.write_text(text)
        extra = {}
        additional_mutations = []
        for filename, extra_edits in REPEAT_EXTRA_EDITS.get(name, {}).items():
            original = ROOT / "snmp3App/src" / filename
            extra_text = original.read_text()
            for old, new in extra_edits:
                if extra_text.count(old) != 1:
                    raise RuntimeError("control source anchor is not unique")
                extra_text = extra_text.replace(old, new)
            changed = item / filename
            changed.write_text(extra_text)
            extra[str(original)] = str(changed)
            additional_mutations.append({"source": str(original), "original_sha256": digest(original),
                                         "mutated_sha256": digest(changed), "edits": extra_edits})
        write_json(item / "mutation.json", {"control": name, "source": str(source), "original_sha256": digest(source),
                   "mutated_sha256": digest(replacement), "edits": edits, "cell": [kind, cell], "check": check,
                   "additional_mutations": additional_mutations})
        rebuilt = ("libsnmp3.so", tests[kind]) + native_products
        for existing in original_products.iterdir():
            if existing.name not in rebuilt:
                (products / existing.name).symlink_to(existing)
        defective = compile_product(selected["libsnmp3.so"], original_products, products, source, replacement, item, extra)
        executable = compile_product(selected[tests[kind]], original_products, products, source, replacement, item, extra)
        # A worker source is rebuilt into the worker or the native library; the library comes first so that
        # the worker links the defective copy and resolves it from its own directory.
        for native_product in native_products:
            compile_product(selected[native_product], original_products, products, source, replacement, item, extra)
        loaded = Path(resolved_support(executable)).resolve() == defective.resolve()
        mode = SUPPORT_CONTROLS[name][1] if name in SUPPORT_CONTROLS else None
        key = (kind, cell, mode) if mode else (kind, cell)
        outcome = run_cell(kind, cell, products, item / "cell", support_mode=mode)
        if cell in ("repeat-detach", "live-dtype", "support-transition"):
            loaded = loaded and outcome["loaded_libraries"].get(str(defective.resolve())) == digest(defective)
        reference = references[key]
        passed = reference["passed_for"][name] and loaded and detected(outcome, check)
        if cell == "live-dtype":
            reference_library = original_products / "libsnmp3.so"
            reference_loaded = reference["loaded_libraries"].get(str(reference_library.resolve())) == digest(reference_library)
            passed = (passed and reference_loaded and dtype_completed(reference) and dtype_completed(outcome) and
                      unique_check(outcome, check, False) and outcome["returncode"] == 1)

        if cell == "support-transition":
            reference_library = original_products / "libsnmp3.so"
            reference_loaded = reference["loaded_libraries"].get(str(reference_library.resolve())) == digest(reference_library)
            passed = (passed and reference_loaded and support_completed(reference, mode) and support_completed(outcome, mode) and
                      unique_check(outcome, check, False) and outcome["returncode"] == 1)

        if cell == "repeat-detach":
            passed = passed and all(any(row.get("name") == required and row.get("passed") is True
                                       for row in outcome["checks"]) for required in
                                    ("records:return", "sanitizer-diagnostics-absent", "secret-sentinels-absent",
                                     "IOC-native-free", "repeat-detach-events", "record-response-drop:normal-stop",
                                     "agent-ipv4-1:normal-stop"))
        results.append({"control": name, "passed": passed, "cell": [kind, cell], "check": check,
                        "reference_passed": reference["passed_for"][name], "defective_library_resolved": loaded,
                        "returncode": outcome["returncode"], "aborted": outcome["aborted"],
                        "forced_cleanup": outcome["forced_cleanup"], "observed": outcome["observed"],
                        "failed_checks": outcome["failed_checks"],
                        "defective_sha256": digest(defective)})
        write_json(output / "results.json", {"passed": all(row["passed"] for row in results),
                   "complete": len(results) == len(args.d7_controls), "controls": results,
                   "references": [dict(value, cell=list(key)) for key, value in references.items()],
                   "inputs": {str(Path(__file__).resolve()): digest(Path(__file__).resolve()),
                              str(args.build_receipt.resolve()): digest(args.build_receipt)}})
    passed = all(row["passed"] for row in results)
    print(("PASS: " if passed else "FAIL: ") + str(output / "results.json"))
    return 0 if passed else 1



# The phase checks of the shutdown cell, written again here so that the controls import no harness.
SHUTDOWN_PHASES = ("prepared", "queued", "AtShutdown", "AfterCloseLinks",
          "AfterStopCallback", "AfterShutdown", "restart")


SHUTDOWN_REQUEST_FIELDS = ("contexts", "active", "pending", "queued", "running", "inert", "entered",
                  "enqueueFailures", "completions", "entryOpen", "drainFailed", "detachAllowed")


SHUTDOWN_RUNTIME_FIELDS = ("admission", "activation", "created", "exited", "joined")


SHUTDOWN_CONTEXT_FIELDS = ("record_null", "attached", "published", "native_success", "revision", "activation", "binding", "generation",
                  "admission", "terminal", "sent", "identity_match", "outcome")


def shutdown_integer_fields(value, fields):
    return isinstance(value, dict) and all(type(value.get(k)) is int for k in fields)


def shutdown_phase_schema(event):
    if not (event.get("case") == "retained" and isinstance(event.get("phase"), str) and
            shutdown_integer_fields(event, ("at_us", "ready", "watchdog", "before_free", "restart", "queue_status",
                                   "queue_size", "queue_used", "result_batches", "retired_batches")) and
            shutdown_integer_fields(event.get("runtime"), SHUTDOWN_RUNTIME_FIELDS) and
            isinstance(event["runtime"].get("state"), str) and
            shutdown_integer_fields(event.get("requests"), SHUTDOWN_REQUEST_FIELDS)):
        return False
    records, contexts, reservations = (event.get(k) for k in ("records", "contexts", "reservations"))
    return (isinstance(records, list) and len(records) == 3 and all(
        shutdown_integer_fields(r, ("dpvt_null", "attached", "pact")) and
        type(r.get("value")) in (int, float) for r in records) and
        isinstance(contexts, list) and len(contexts) in (0, 2) and
        all(shutdown_integer_fields(c, SHUTDOWN_CONTEXT_FIELDS) for c in contexts) and
        isinstance(reservations, list) and len(reservations) == 1 and
        all(shutdown_integer_fields(q, ("address", "count", "bytes", "undelivered", "retirement_pending"))
            for q in reservations))


def shutdown_phase_inventory(observed):
    phases = [e for e in observed if e.get("event") == "shutdown_phase"]
    return (tuple(e.get("phase") for e in phases) == SHUTDOWN_PHASES and all(map(shutdown_phase_schema, phases)) and
            all(a["at_us"] < b["at_us"] for a, b in zip(phases, phases[1:])) and
            not any(e.get("event") == "shutdown_observer_error" for e in observed))


SHUTDOWN_CONTROLS = {
    "nonisolated-release-after-join": ("Register.cpp", "retained-contexts-after-callback-join", [
        ('} else if(state==initHookAfterShutdown && isolatedCleanup) {',
         '} else if(state==initHookAfterStopCallback || (state==initHookAfterShutdown && isolatedCleanup)) {')]),
    "nonisolated-release-after-shutdown": ("Register.cpp", "retained-contexts-after-shutdown", [
        ('} else if(state==initHookAfterShutdown && isolatedCleanup) {',
         '} else if(state==initHookAfterShutdown) {')]),
    "nonisolated-detach-dpvt": ("Request.cpp", "retained-record-dpvt-detached", [
        ('if(context.record && context.record->dpvt==&context)context.record->dpvt=nullptr;',
         '(void)context.record;')]),
    "nonisolated-detach-record": ("Request.cpp", "retained-context-record-detached", [
        ('context.record=nullptr;', '(void)context.record;')]),
    "nonisolated-late-entry": ("Request.cpp", "retained-late-callbacks-inert", [
        ('if(!self.entryOpen) {', 'if(false && !self.entryOpen) {')]),
    "nonisolated-false-drain": ("Request.cpp", "retained-drain-expiry-recorded", [
        ('if(!drained)drainFailed=true;', '(void)drained;')]),
}


def run_shutdown(products, output):
    argv = ["bash", str(ROOT / "tests/rewrite/test_record_shutdown.bash"), "--case", "retained",
            "--products", str(products), "--sanitizers", "--output", str(output)]
    with output.with_suffix(".stdout").open("xb") as stdout, output.with_suffix(".stderr").open("xb") as stderr:
        child = subprocess.Popen(argv, stdout=stdout, stderr=stderr)
        code = waited(child, 120)
    receipt = {"argv": argv, "returncode": code, "pid": child.pid, "child_reaped": True}
    write_json(output.with_suffix(".receipt.json"), receipt)
    result = json.loads((output / "retained/results.json").read_text())
    result["runner_returncode"] = code
    return result


def unique_check(outcome, name, expected):
    matches = [row for row in outcome["checks"] if row.get("name") == name]
    return len(matches) == 1 and matches[0].get("passed") is expected


def shutdown_completed(outcome):
    required = ("retained-actual-IOC-ready", "retained-actual-Base-shutdown-order",
                "retained-no-watchdog-or-isolated-free", "retained-all-child-receipts-clean",
                "sanitizer-diagnostics-absent", "secret-sentinels-absent", "retained-IOC-native-free",
                "retained-worker-reaped", "retained-actual-owned-worker", "retained-exit-before-deadlines",
                "retained-both-CA-records-active", "retained-pending-before-exit",
                "retained-native-retired-before-exit", "retained-two-queued-before-exit",
                "retained-real-GET-SET-responses")
    return (not outcome["aborted"] and outcome["cleanup_passed"] and
            shutdown_phase_inventory(outcome["observations"]) and
            all(unique_check(outcome, check, True) for check in required))


def main_shutdown(args, jobs, output):
    selected = {Path(job["argv"][-1]).name: job for job in jobs}
    original_products = Path(selected["libsnmp3.so"]["argv"][-1]).parent
    rebuilt = ("libsnmp3.so", "snmp3ShutdownTest")
    for job in jobs:
        product = Path(job["argv"][-1])
        if job["returncode"] != 0 or digest(product) != job["product_sha256"]:
            raise RuntimeError("sanitizer product receipt mismatch")
        for name, expected in job["sources"].items():
            if digest(Path(name)) != expected:
                raise RuntimeError("sanitizer source receipt mismatch")
    reference = run_shutdown(original_products, output / "reference")
    reference_support = original_products / "libsnmp3.so"
    reference_loaded = reference["ioc_libraries"].get(str(reference_support.resolve())) == digest(reference_support)
    results = []
    for name in args.shutdown_controls or SHUTDOWN_CONTROLS:
        filename, check, edits = SHUTDOWN_CONTROLS[name]
        item = output / name
        item.mkdir(mode=0o700)
        products = item / "products"
        products.mkdir(mode=0o700)
        source = ROOT / "snmp3App/src" / filename
        text = source.read_text()
        for old, new in edits:
            if text.count(old) != 1:
                raise RuntimeError("control source anchor is not unique")
            text = text.replace(old, new)
        replacement = item / filename
        replacement.write_text(text)
        write_json(item / "mutation.json", {"control": name, "source": str(source), "edits": edits,
                   "original_sha256": digest(source), "mutated_sha256": digest(replacement),
                   "case": "retained", "check": check})
        for existing in original_products.iterdir():
            if existing.name not in rebuilt:
                (products / existing.name).symlink_to(existing)
        defective = compile_product(selected[rebuilt[0]], original_products, products, source, replacement, item)
        executable = compile_product(selected[rebuilt[1]], original_products, products, source, replacement, item)
        outcome = run_shutdown(products, item / "run")
        loaded = (Path(resolved_support(executable)).resolve() == defective.resolve() and
                  outcome["ioc_libraries"].get(str(defective.resolve())) == digest(defective))
        reference_passed = (reference["passed"] and reference["runner_returncode"] == 0 and
                            reference_loaded and shutdown_completed(reference) and unique_check(reference, check, True))
        passed = (reference_passed and loaded and shutdown_completed(outcome) and
                  outcome["runner_returncode"] == 1 and unique_check(outcome, check, False))
        results.append({"control": name, "check": check, "passed": passed,
                        "reference_passed": reference_passed, "defective_library_loaded": loaded,
                        "defective_sha256": digest(defective), "lifecycle_completed": shutdown_completed(outcome),
                        "cleanup_passed": outcome["cleanup_passed"], "runner_returncode": outcome["runner_returncode"],
                        "failed_checks": [row["name"] for row in outcome["checks"] if not row["passed"]]})
        write_json(output / "results.json", {"passed": all(row["passed"] for row in results),
                   "complete": len(results) == len(args.shutdown_controls or SHUTDOWN_CONTROLS),
                   "controls": results, "reference": str(output / "reference/retained/results.json"),
                   "inputs": {str(Path(__file__).resolve()): digest(Path(__file__).resolve()),
                              str(args.build_receipt.resolve()): digest(args.build_receipt)}})
    passed = all(row["passed"] for row in results)
    print(("PASS: " if passed else "FAIL: ") + str(output / "results.json"))
    return 0 if passed else 1

# The phase checks of the startup cell, written again here so that the controls import no harness.
STARTUP_PHASE_FIELDS = ("at_us", "before_free", "restart", "admission", "activation", "created", "exited",
                "joined", "inventory", "active", "pending", "queued", "entered", "completions",
                "entry_open", "detach_allowed", "drain_failed")


STARTUP_CONTEXT_FIELDS = ("record_null", "attached", "handle", "generation", "admission", "published",
                  "native_success", "terminal")


def startup_ints(item, names):
    return isinstance(item, dict) and all(type(item.get(k)) is int for k in names)


def startup_phase_schema(item):
    return (startup_ints(item, STARTUP_PHASE_FIELDS) and isinstance(item.get("state"), str) and
            isinstance(item.get("records"), list) and len(item["records"]) == 4 and all(
                startup_ints(r, ("dpvt_null", "attached", "pact", "stat", "sevr")) and
                type(r.get("value")) in (int, float) for r in item["records"]) and
            isinstance(item.get("contexts"), list) and len(item["contexts"]) in (0, 2) and
            all(startup_ints(c, STARTUP_CONTEXT_FIELDS) for c in item["contexts"]) and
            isinstance(item.get("reservations"), list) and len(item["reservations"]) == 1 and
            all(startup_ints(q, ("count", "bytes", "undelivered", "retirement_pending")) for q in item["reservations"]))


def startup_phase_inventory(observed, failure):
    expected = ["initialized", "started"] + (["attempted", "stop1", "stop2"] if failure else ["completed"])
    expected += ["AtShutdown", "AfterCloseLinks", "AfterStopCallback", "AfterShutdown"]
    if failure:
        expected.append("restart")
    phases = [e for e in observed if e.get("event") == "startup_phase"]
    attempts = [e for e in observed if e.get("event") == "startup_process"]
    return ([e.get("phase") for e in phases] == expected and all(map(startup_phase_schema, phases)) and
            all(a["at_us"] < b["at_us"] for a, b in zip(phases, phases[1:])) and
            [e.get("slot") for e in attempts] == [0, 1] and all(startup_ints(e, ("status",)) for e in attempts) and
            not any(e.get("event") == "startup_observer_error" for e in observed))


STARTUP_CONTROLS = {
    "startup-failed-state-lost": ("Runtime.cpp", "startup-failed-state-preserved", [
        ('if(reconciled && drained && !recordDrainFailed && current.state==State::IncompleteStopped)',
         'if(current.state==State::Failed)current.state=State::Stopped;\n        if(reconciled && drained && !recordDrainFailed && current.state==State::IncompleteStopped)')]),
    "startup-ownerless-accepted": ("Request.cpp", "startup-no-accepted-work", [
        ('require(producers && entryOpen && context.owner==activation && !context.active &&',
         'if(!producers) { context.active=true; context.record->pact=TRUE; return; }\n    require(producers && entryOpen && context.owner==activation && !context.active &&')]),
    "startup-refusal-alarm-omitted": ("DeviceSupport.cpp", "startup-admission-refused-with-alarm", [
        ('} catch(const NotAdmitted&) { recGblSetSevrMsg(record,error,INVALID_ALARM,"%s",NotAdmittedMessage); return -1; }',
         '} catch(const NotAdmitted&) { (void)error; return -1; }')]),
    "startup-release-after-join": ("Register.cpp", "startup-storage-retained-after-join", [
        ('} else if(state==initHookAfterShutdown && isolatedCleanup) {',
         '} else if(state==initHookAfterStopCallback || (state==initHookAfterShutdown && isolatedCleanup)) {')]),
    "startup-release-after-shutdown": ("Register.cpp", "startup-storage-retained-after-shutdown", [
        ('} else if(state==initHookAfterShutdown && isolatedCleanup) {',
         '} else if(state==initHookAfterShutdown) {')]),
    "startup-detach-dpvt": ("Request.cpp", "startup-record-pointers-cleared", [
        ('if(context.record && context.record->dpvt==&context)context.record->dpvt=nullptr;', '(void)context.record;')]),
    "startup-detach-record": ("Request.cpp", "startup-context-pointers-cleared", [
        ('context.record=nullptr;', '(void)context.record;')]),
}


def run_startup(products, output, phase):
    case = "thread-break" if phase == "thread" else "failure-break"
    argv = ["bash", str(ROOT / "tests/rewrite/test_record_startup.bash"), "--case", case,
            "--products", str(products), "--sanitizers", "--output", str(output)]
    with output.with_suffix(".stdout").open("xb") as stdout, output.with_suffix(".stderr").open("xb") as stderr:
        child = subprocess.Popen(argv, stdout=stdout, stderr=stderr)
        code = waited(child, 120)
    write_json(output.with_suffix(".receipt.json"), {"argv": argv, "returncode": code,
               "pid": child.pid, "child_reaped": True})
    result = json.loads((output / case / "results.json").read_text())
    result["runner_returncode"] = code
    return result


def startup_completed(outcome, phase):
    required = ("startup-phase-inventory", "startup-two-contexts-before-runtime",
                ("startup-thread-failed-before-processing" if phase == "thread" else "startup-preflight-failed-before-processing"),
                "startup-rejection-diagnostics",
                "startup-real-shutdown-order", "startup-no-isolated-cleanup",
                "startup-all-child-receipts-clean", "startup-IOC-native-free",
                "sanitizer-diagnostics-absent", "secret-sentinels-absent")
    if phase == "thread":
        required += ("startup-trace-complete", "startup-parent-limit-preserved",
                     "startup-thread-limit-restored", "startup-real-kernel-thread-refusal")
    return (not outcome["aborted"] and outcome["cleanup_passed"] and
            startup_phase_inventory(outcome["observations"], True) and
            all(unique_check(outcome, name, True) for name in required))


def main_startup(args, jobs, output):
    phase = args.startup_phase or "preflight"
    case = "thread-break" if phase == "thread" else "failure-break"
    selected = {Path(job["argv"][-1]).name: job for job in jobs}
    original = Path(selected["libsnmp3.so"]["argv"][-1]).parent
    rebuilt = ("libsnmp3.so", "snmp3StartupTest")
    for job in jobs:
        product = Path(job["argv"][-1])
        if job["returncode"] != 0 or digest(product) != job["product_sha256"]:
            raise RuntimeError("sanitizer product receipt mismatch")
        if any(digest(Path(name)) != expected for name, expected in job["sources"].items()):
            raise RuntimeError("sanitizer source receipt mismatch")
    reference = run_startup(original, output / "reference", phase)
    reference_support = original / "libsnmp3.so"
    reference_loaded = reference["ioc_libraries"].get(str(reference_support.resolve())) == digest(reference_support)
    results = []
    names = args.startup_controls or STARTUP_CONTROLS
    for name in names:
        filename, check, edits = STARTUP_CONTROLS[name]
        if phase == "thread" and name == "startup-ownerless-accepted":
            # An accepted request without a Runtime producer has no callback that can run.
            edits = [(old, new.replace("if(!producers)", "if(!Runtime::instance().snapshot().admission)")
                      .replace("context.active=true;", "context.active=true; context.callbackState=CallbackState::Inert;"))
                     for old, new in edits]
        if phase == "preflight" and name == "startup-refusal-alarm-omitted":
            # Without a Runtime producer the state check of Requests::admit refuses the request, so the alarm comes
            # from the handler of any other exception, not from the one of a refused admission.
            edits = [('    catch(const std::exception&) { recGblSetSevr(record,error,INVALID_ALARM); return -1; }',
                      '    catch(const std::exception&) { (void)error; return -1; }')]
        item = output / name
        item.mkdir(mode=0o700)
        products = item / "products"
        products.mkdir(mode=0o700)
        source = ROOT / "snmp3App/src" / filename
        text = source.read_text()
        for old, new in edits:
            if text.count(old) != 1:
                raise RuntimeError("startup control source anchor is not unique")
            text = text.replace(old, new)
        replacement = item / filename
        replacement.write_text(text)
        write_json(item / "mutation.json", {"control": name, "source": str(source), "edits": edits,
                   "original_sha256": digest(source), "mutated_sha256": digest(replacement),
                   "case": case, "phase": phase, "check": check})
        for existing in original.iterdir():
            if existing.name not in rebuilt:
                (products / existing.name).symlink_to(existing)
        defective = compile_product(selected[rebuilt[0]], original, products, source, replacement, item)
        executable = compile_product(selected[rebuilt[1]], original, products, source, replacement, item)
        outcome = run_startup(products, item / "run", phase)
        loaded = (Path(resolved_support(executable)).resolve() == defective.resolve() and
                  outcome["ioc_libraries"].get(str(defective.resolve())) == digest(defective))
        reference_passed = (reference["passed"] and reference["runner_returncode"] == 0 and reference_loaded and
                            startup_completed(reference, phase) and unique_check(reference, check, True))
        passed = (reference_passed and loaded and startup_completed(outcome, phase) and outcome["runner_returncode"] == 1 and
                  unique_check(outcome, check, False))
        results.append({"control": name, "check": check, "passed": passed, "reference_passed": reference_passed,
                        "defective_library_loaded": loaded, "defective_sha256": digest(defective),
                        "lifecycle_completed": startup_completed(outcome, phase), "cleanup_passed": outcome["cleanup_passed"],
                        "runner_returncode": outcome["runner_returncode"],
                        "failed_checks": [row["name"] for row in outcome["checks"] if not row["passed"]]})
        write_json(output / "results.json", {"passed": all(row["passed"] for row in results),
                   "complete": len(results) == len(names), "controls": results,
                   "reference": str(output / "reference" / case / "results.json"), "phase": phase,
                   "inputs": {str(Path(__file__).resolve()): digest(Path(__file__).resolve()),
                              str(args.build_receipt.resolve()): digest(args.build_receipt)}})
    passed = all(row["passed"] for row in results)
    print(("PASS: " if passed else "FAIL: ") + str(output / "results.json"))
    return 0 if passed else 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build-receipt", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--controls", nargs="+", choices=tuple(CONTROLS), default=None)
    parser.add_argument("--d7-controls", nargs="+", choices=tuple(D7_CONTROLS))
    parser.add_argument("--shutdown-controls", nargs="*", choices=tuple(SHUTDOWN_CONTROLS))
    parser.add_argument("--startup-controls", nargs="*", choices=tuple(STARTUP_CONTROLS))
    parser.add_argument("--dtype-controls", nargs="*", choices=tuple(DTYPE_CONTROLS))
    parser.add_argument("--support-controls", nargs="*", choices=tuple(SUPPORT_CONTROLS))
    parser.add_argument("--startup-phase", choices=("preflight", "thread"),
                        help="startup-control phase (default: preflight); requires --startup-controls")
    args = parser.parse_args()
    if args.startup_phase is not None and args.startup_controls is None:
        parser.error("--startup-phase requires --startup-controls")
    if sum((args.controls is not None, bool(args.d7_controls), args.shutdown_controls is not None,
            args.startup_controls is not None, args.dtype_controls is not None, args.support_controls is not None)) > 1:
        parser.error("select one control group")
    output = args.output.resolve()
    output.mkdir(mode=0o700)
    jobs = json.loads(args.build_receipt.read_text())["products"]
    if args.dtype_controls is not None or args.support_controls is not None:
        for job in jobs:
            product = Path(job["argv"][-1])
            if job["returncode"] != 0 or digest(product) != job["product_sha256"]:
                raise RuntimeError("sanitizer product receipt mismatch")
            if any(digest(Path(name)) != expected for name, expected in job["sources"].items()):
                raise RuntimeError("sanitizer source receipt mismatch")
        args.d7_controls = (args.support_controls or list(SUPPORT_CONTROLS)) if args.support_controls is not None else (args.dtype_controls or list(DTYPE_CONTROLS))
        return main_d7(args, jobs, output)
    if args.startup_controls is not None:
        return main_startup(args, jobs, output)
    if args.shutdown_controls is not None:
        return main_shutdown(args, jobs, output)
    if args.d7_controls:
        return main_d7(args, jobs, output)
    selected = {Path(job["argv"][-1]).name: job for job in jobs}
    support_job = selected["libsnmp3.so"]
    test_job = selected["snmp3RecordTest"]
    original_products = Path(support_job["argv"][-1]).parent
    results = []
    for name in args.controls or CONTROLS:
        item = output / name
        item.mkdir(mode=0o700)
        products = item / "products"
        products.mkdir(mode=0o700)
        source_name, case, edits, expected = CONTROLS[name]
        source = ROOT / "snmp3App/src" / source_name
        text = source.read_text()
        for old, new in edits:
            if text.count(old) != 1:
                raise RuntimeError("control source anchor is not unique")
            text = text.replace(old, new)
        replacement = item / source_name
        replacement.write_text(text)
        write_json(item / "mutation.json", {"control": name, "source": str(source),
                   "original_sha256": digest(source), "mutated_sha256": digest(replacement),
                   "edits": edits, "expected_assertion": expected})
        for product_name in ("libsnmp3Wire.so", "libsnmp3Native.so", "snmp3NativeProbe", "snmp3Worker", "snmp3NativeAgent"):
            (products / product_name).symlink_to(original_products / product_name)
        defective = compile_product(support_job, original_products, products, source, replacement, item)
        compile_product(test_job, original_products, products, source, replacement, item)
        argv = [sys.executable, str(ROOT / "tests/rewrite/test_records.py"), "--case", case,
                "--products", str(products), "--sanitizers", "--output", str(item / "run")]
        with (item / "driver.stdout").open("xb") as stdout, (item / "driver.stderr").open("xb") as stderr:
            child = subprocess.Popen(argv, stdout=stdout, stderr=stderr)
            code = waited(child, 60)
        run = item / "run"
        receipt = json.loads((run / "records.receipt.json").read_text())
        diagnostic = (run / "records.stderr").read_text()
        observed = expected in diagnostic
        loaded = receipt["loaded_libraries"].get(str(defective.resolve())) == digest(defective)
        passed = code == 1 and receipt["returncode"] == 1 and not receipt["forced_cleanup"] and observed and loaded
        if name == "stale-generation":
            summary = json.loads((run / "results.json").read_text())
            events = json.loads((run / "record-observations.json").read_text())
            cleanup = [e for e in events if e.get("event") == "record_ipc_cleanup"]
            required = {"stale-record-helper-cleanup", "stale-record-real-frame-fault",
                        "stale-response:normal-stop", "agent-ipv4-1:normal-stop",
                        "secret-sentinels-absent", "sanitizer-diagnostics-absent"}
            checks = [row for row in summary["checks"] if row.get("name") in required]
            passed = (passed and not summary["aborted"] and len(cleanup) == 1 and cleanup[0].get("passed") is True
                      and len(checks) == len(required) and all(row.get("passed") is True for row in checks))
        results.append({"control": name, "passed": passed, "detected_assertion": observed,
                        "actual_defective_library_loaded": loaded, "driver_returncode": code,
                        "driver_pid": child.pid, "driver_reaped": True,
                        "scope": "Shipped Base record/DSET/Runtime/Scheduler/IPC/worker/native/agent path"})
        write_json(output / "results.json", {"passed": all(row["passed"] for row in results),
                   "complete": len(results) == len(args.controls or CONTROLS), "controls": results,
                   "inputs": {str(Path(__file__).resolve()): digest(Path(__file__).resolve()),
                              str(args.build_receipt.resolve()): digest(args.build_receipt)},
                   "pending": "Selected controls only; complete T14 requires canonical clause reconciliation"})
    passed = all(row["passed"] for row in results)
    print(("PASS: " if passed else "FAIL: ") + str(output / "results.json"))
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
