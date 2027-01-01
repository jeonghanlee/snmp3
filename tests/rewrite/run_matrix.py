#!/usr/bin/env python3
"""Run the integrated qualification matrix of one environment and write a cell table.

Stages, in order:
  environment   OS, kernel, commit, tree state, tool versions and product hashes -> environment.json
                The commit comes from git; a copy made by git archive carries it in a .commit file at the root and
                records the tree state as unverified.
  ordinary      the regression set on the ordinary products
  instrumented  the ASan and UBSan build and the runners that accept --sanitizers
  controls      every control group of control-groups.json through controls.pl (needs the instrumented build)
  load          warm-up, then the mixed sustained load of the module database tool with resource sampling

Instrumented products and the controls run where the environment policy asks for them: by default on Debian 13 and
Rocky Linux 8.10 only. Elsewhere those cells are written as NOT APPLICABLE and never as PASS. The thread sanitizer
cell tsan builds the module and its test programs with -fsanitize=thread and runs them; it runs with the instrumented
stage and under the same policy, is NOT APPLICABLE where that policy excludes the environment, and is NOT RUN in a run
that has no instrumented stage.

cells.tsv has one row per cell: name, status, return code, seconds, detail. A status is PASS, FAIL, INCOMPLETE,
NOT RUN or NOT APPLICABLE. FAIL means the cell ran and wrote a results.json that does not pass. INCOMPLETE means the
evidence is missing: a required product is absent, or the cell ended without a results.json. The exit code is 1 when
any cell is FAIL, otherwise 2 when any cell is INCOMPLETE, otherwise 0. The output directory must not exist.

--rehearsal runs a short bounded set (spawn-descriptors, rec-baseline, supervisor-ioc and a 30 s idle plus 60 s load)
to check the path before a long run. A rehearsal never stands for the complete matrix.
"""
import argparse
import hashlib
import json
import os
import platform
import shlex
import shutil
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
INSTRUMENTED_OS = {("debian", "13"), ("rocky", "8.10")}

REQUIRED = ("bin/linux-x86_64/snmp3Ioc", "bin/linux-x86_64/snmp3Worker", "bin/linux-x86_64/snmp3NativeProbe",
            "bin/linux-x86_64/snmp3IpcTest", "bin/linux-x86_64/snmp3RecordTest", "dbd/snmp3RecordTest.dbd",
            "lib/linux-x86_64/libsnmp3.so", "lib/linux-x86_64/libsnmp3Wire.so", "lib/linux-x86_64/libsnmp3Native.so",
            "bin/linux-x86_64/snmp3MibCheck.pl", "bin/linux-x86_64/snmp3MibDraft.pl")
# The MIB files of the cell mib-tools that no repository of this module holds: the PowerNet MIB of the application
# repository and the TRIPPLITE MIBs; without them the cell is NOT APPLICABLE.
MIB_TOOLS_FILES = (Path.home() / "gitsrc/apcpdu/mibs/PowerNet-MIB",
                   Path.home() / "gitsrc/alliocs/tripplitepdu/mibs/TRIPPLITE-PRODUCTS.MIB",
                   Path.home() / "gitsrc/alliocs/tripplitepdu/mibs/TRIPPLITE.MIB")
REHEARSAL_CELLS = ["spawn-descriptors", "rec-baseline", "supervisor-ioc", "load-sustained"]

RECORD_CASES = ("baseline scan-proc alarm-flow chain-flow queued-simm boundaries retirement-flow edges alarms active "
                "policy numeric shutdown queued-shutdown stop-queued active-unforced accounting deadline-queue "
                "near-deadline rebuild stop-inflight stop-enqueue-failed stop-downstream live-detach repeat-detach "
                "contract stale-record final-clauses wake-loop reply-time").split()
# The cases that test_records.bash runs; the other cases run in test_records.py.
MOVED_RECORD_CASES = ("baseline", "shutdown", "queued-shutdown", "edges", "accounting", "near-deadline", "deadline-queue", "queued-simm",
                       "retirement-flow", "stop-inflight", "stop-downstream", "alarms", "stop-enqueue-failed", "policy", "live-detach",
                       "stop-queued", "rebuild", "wake-loop", "repeat-detach", "reply-time")


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def os_release():
    fields = {}
    try:
        for line in Path("/etc/os-release").read_text().splitlines():
            if "=" in line:
                key, _, value = line.partition("=")
                fields[key] = value.strip().strip('"')
    except OSError:
        pass
    return fields


def base_path():
    for line in (ROOT / "configure/RELEASE.local").read_text().splitlines():
        if line.strip().startswith("EPICS_BASE") and "=" in line:
            return line.split("=", 1)[1].strip()
    raise SystemExit("configure/RELEASE.local names no EPICS_BASE")


def output_of(command):
    try:
        return subprocess.run(command, capture_output=True, text=True, timeout=60).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return ""


def source_identity():
    """The commit of the sources and how it was learned: from git, or from a .commit file of an archive copy."""
    commit = output_of(["git", "-C", str(ROOT), "rev-parse", "HEAD"])
    if commit:
        modified = bool(output_of(["git", "-C", str(ROOT), "status", "--porcelain", "--untracked-files=no"]))
        return commit, "git", modified
    try:
        return (ROOT / ".commit").read_text().strip(), "archive", None
    except OSError:
        return "", "unknown", None


def environment_record(base):
    release = os_release()
    commit, commit_source, modified = source_identity()
    products = {}
    for pattern in ("bin/linux-x86_64/snmp3Ioc", "bin/linux-x86_64/snmp3Worker", "bin/linux-x86_64/snmp3NativeProbe",
                    "lib/linux-x86_64/libsnmp3.so", "lib/linux-x86_64/libsnmp3Wire.so",
                    "lib/linux-x86_64/libsnmp3Native.so"):
        path = ROOT / pattern
        products[pattern] = sha256(path) if path.exists() else None
    return {"date_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
            "os_id": release.get("ID"), "os_version_id": release.get("VERSION_ID"),
            "os_pretty_name": release.get("PRETTY_NAME"), "kernel": platform.release(), "machine": platform.machine(),
            "commit": commit, "commit_source": commit_source, "tree_modified": modified,
            "net_snmp": output_of(["net-snmp-config", "--version"]), "epics_base": base,
            "python": platform.python_version(), "product_sha256": products,
            "cpus_online": os.cpu_count(), "cpus_usable": len(os.sched_getaffinity(0)),
            "mem_total_kb": memory_total_kb()}


def memory_total_kb():
    try:
        for line in Path("/proc/meminfo").read_text().splitlines():
            if line.startswith("MemTotal:"):
                return int(line.split()[1])
    except (OSError, ValueError):
        pass
    return None


def missing_products():
    return [name for name in REQUIRED if not (ROOT / name).exists()]


class Matrix:
    def __init__(self, output, only, timeout, prune=False):
        self.output = output
        self.only = only
        self.timeout = timeout
        self.prune = prune
        self.baseline = None
        self.cells = []

    def selected(self, name):
        return not self.only or any(token in name for token in self.only)

    def record(self, name, status, rc="", seconds="", detail=""):
        self.cells.append((name, status, rc, seconds, detail))
        with (self.output / "cells.tsv").open("a") as f:
            f.write("\t".join(str(x) for x in (name, status, rc, seconds, detail)) + "\n")
        print(f"{status:15s} {name}" + (f"  rc={rc} {seconds}s" if rc != "" else ""), flush=True)

    def run(self, name, argv, timeout=None, env=None, keep=False):
        if not self.selected(name):
            return None
        started = time.monotonic()
        log = self.output / f"{name}.log"
        try:
            with log.open("wb") as f:
                result = subprocess.run(argv, cwd=ROOT, stdout=f, stderr=subprocess.STDOUT, env=env,
                                        timeout=timeout or self.timeout)
            rc = result.returncode
            detail = ""
        except subprocess.TimeoutExpired:
            rc, detail = 124, "timeout"
        seconds = round(time.monotonic() - started)
        directory = Path(argv[argv.index("--output") + 1]) if "--output" in argv else None
        if self.prune and not keep and rc == 0 and directory:
            self.prune_output(name, directory)
        status = "PASS" if rc == 0 else "FAIL"
        if rc != 0 and detail != "timeout" and directory and not self.has_results(directory):
            status, detail = "INCOMPLETE", "no results.json"
        self.record(name, status, rc, seconds, detail)
        return rc

    @staticmethod
    def has_results(directory):
        return any((directory / name).exists() for name in ("results.json", "module-results.json"))

    def prune_output(self, name, directory):
        """Keeps the results file of a passed cell and removes the rest of its output directory."""
        results = directory / "results.json"
        if results.exists():
            (self.output / f"{name}.results.json").write_bytes(results.read_bytes())
        shutil.rmtree(directory, ignore_errors=True)


def py(*args):
    return [sys.executable, *args]


def record_command(case, *args):
    # A case that is moved runs in the bash cell; the others still run in test_records.py.
    if case in MOVED_RECORD_CASES:
        return ["bash", "tests/rewrite/test_records.bash", "--case", case, *args]
    return py("tests/rewrite/test_records.py", "--case", case, *args)


def ordinary(matrix, base):
    out = matrix.output
    for case in RECORD_CASES:
        matrix.run(f"rec-{case}", record_command(case, "--output", str(out / f"o-rec-{case}")))
    matrix.run("record-shutdown", ["bash", "tests/rewrite/test_record_shutdown.bash", "--output", str(out / "o-shutdown")])
    matrix.run("record-startup", ["bash", "tests/rewrite/test_record_startup.bash", "--output", str(out / "o-startup")])
    matrix.run("record-ca", ["bash", "tests/rewrite/test_record_ca.bash", "--output", str(out / "o-ca")])
    matrix.run("supervisor-ioc", ["bash", "tests/rewrite/test_supervisor_ioc.bash", "--ioc", "--output", str(out / "o-supervisor")])
    matrix.run("qualification", py("tests/rewrite/test_qualification.py", "--output", str(out / "o-qualification")))
    matrix.run("r5-components", ["bash", "tests/rewrite/test_r5_components.bash", "--output", str(out / "o-components")])
    matrix.run("spawn-descriptors", ["bash", "tests/rewrite/test_spawn_descriptors.bash", "--output", str(out / "o-spawn")])
    matrix.run("r5-operator", ["bash", "tests/rewrite/test_r5_operator.bash", "--output", str(out / "o-operator")])
    matrix.run("native-adapter", py("tests/rewrite/test_native.py", "--phase", "adapter", "--output", str(out / "o-native")))
    matrix.run("config", ["bash", "tests/rewrite/test_config.bash", "--base", base, "--output", str(out / "o-config")])
    matrix.run("lifecycle", ["bash", "tests/rewrite/test_lifecycle.bash", "--base", base, "--output", str(out / "o-lifecycle")])
    matrix.run("request-sizing", ["bash", "tests/rewrite/test_request_sizing.bash", "--output", str(out / "o-request-sizing")])
    matrix.run("getbulk", ["bash", "tests/rewrite/test_getbulk.bash", "--output", str(out / "o-getbulk")])
    matrix.run("message-size", ["bash", "tests/rewrite/test_message_size.bash", "--output", str(out / "o-message-size")])
    matrix.run("recovery", ["bash", "tests/rewrite/test_recovery.bash", "--output", str(out / "o-recovery")])
    matrix.run("set-contract", ["bash", "tests/rewrite/test_set_contract.bash", "--output", str(out / "o-set-contract")])
    matrix.run("library-names", ["bash", "tests/rewrite/test_library_names.bash", "--output", str(out / "o-library-names")])
    matrix.run("localized-key", ["bash", "tests/rewrite/test_localized_key.bash", "--output", str(out / "o-localized-key")])
    matrix.run("module-state", ["bash", "tests/rewrite/test_module_state.bash", "--output", str(out / "o-module-state")])
    matrix.run("shell-config", ["bash", "tests/rewrite/test_shell_config.bash", "--output", str(out / "o-shell-config")])
    matrix.run("mib-names", ["bash", "tests/rewrite/test_mib_names.bash", "--output", str(out / "o-mib-names")])
    matrix.run("reply-driven", ["bash", "tests/rewrite/test_reply_driven.bash", "--output", str(out / "o-reply-driven")])
    mib_tools(matrix)


def mib_tools(matrix):
    """The MIB tools cell; --baseline-products names the products of the unchanged tree for its --resolve check."""
    missing = [str(path.parent) for path in MIB_TOOLS_FILES if not path.exists()]
    if missing:
        if matrix.selected("mib-tools"):
            matrix.record("mib-tools", "NOT APPLICABLE", detail="MIB files not found in " + ", ".join(sorted(set(missing))))
        return
    argv = ["bash", "tests/rewrite/test_mib_tools.bash", "--output", str(matrix.output / "o-mib-tools")]
    if matrix.baseline:
        argv += ["--baseline-products", str(matrix.baseline)]
    matrix.run("mib-tools", argv)


def instrumented(matrix):
    out = matrix.output
    build = out / "san"
    rc = matrix.run("san-build", py("tests/rewrite/build_r5_sanitizers.py", "--output", str(build)), keep=True)
    if rc != 0:
        return None
    products = str(build / "products")
    common = ["--products", products, "--sanitizers"]
    for case in RECORD_CASES:
        matrix.run(f"san-rec-{case}", record_command(case, *common, "--output", str(out / f"s-rec-{case}")))
    matrix.run("san-record-shutdown", ["bash", "tests/rewrite/test_record_shutdown.bash", *common, "--output", str(out / "s-shutdown")])
    matrix.run("san-record-startup", ["bash", "tests/rewrite/test_record_startup.bash", *common, "--output", str(out / "s-startup")])
    matrix.run("san-record-ca", ["bash", "tests/rewrite/test_record_ca.bash", *common, "--output", str(out / "s-ca")])
    matrix.run("san-supervisor-ioc", ["bash", "tests/rewrite/test_supervisor_ioc.bash", "--ioc", *common, "--output", str(out / "s-supervisor")])
    matrix.run("san-qualification", py("tests/rewrite/test_qualification.py", *common, "--output", str(out / "s-qualification")))
    matrix.run("san-r5-components", ["bash", "tests/rewrite/test_r5_components.bash", *common, "--output", str(out / "s-components")])
    matrix.run("san-native-adapter", py("tests/rewrite/test_native.py", "--phase", "adapter", "--sanitizers",
                                         "--output", str(out / "s-native")))
    return build / "sanitizer-build.json"


def controls(matrix, receipt):
    # Each group of control-groups.json names rows of tests/rewrite/mutations/controls.json; controls.pl runs them.
    groups = json.loads((HERE / "control-groups.json").read_text())
    out = matrix.output
    runner = ["perl", "tests/rewrite/controls.pl", "--build-receipt", str(receipt)]
    for option, names in groups.items():
        label = option.lstrip("-")
        rows = [word for name in names for word in ("--id", name)]
        if option == "--startup-controls":
            for phase in ("preflight", "thread"):
                matrix.run(f"ctl-startup-{phase}", runner + ["--output", str(out / f"c-startup-{phase}"),
                                                             "--phase", phase, *rows], timeout=7200)
        else:
            matrix.run(f"ctl-{label}", runner + ["--output", str(out / f"c-{label}"), *rows], timeout=7200)


def load(matrix, warmup, seconds, sample):
    argv = py("docs/snmp-performance/tools/run_module_database.py", "--output", str(matrix.output / "load"),
              "--idle-seconds", str(warmup), "--seconds", str(seconds), "--sample-seconds", str(sample),
              "--delays", "0", "--versions", "3")
    matrix.run("load-sustained", argv, timeout=warmup + seconds + 1800)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--output", required=True, type=Path, help="new directory for logs, environment.json, cells.tsv")
    parser.add_argument("--stages", default="environment,ordinary,instrumented,controls,load",
                        help="comma list of stages (default: all)")
    parser.add_argument("--instrumented", choices=("auto", "yes", "no"), default="auto",
                        help="auto: Debian 13 and Rocky Linux 8.10 only")
    parser.add_argument("--only", action="append", default=[],
                        help="run only the cells whose name contains this text (repeatable)")
    parser.add_argument("--timeout", type=int, default=1200, help="seconds allowed per cell (default 1200)")
    parser.add_argument("--prune", action="store_true",
                        help="after a passed cell keep its log and results.json and remove its output directory "
                             "(for guests with little disk); a failed cell keeps everything")
    parser.add_argument("--warmup-seconds", type=int, default=300)
    parser.add_argument("--load-seconds", type=int, default=3600)
    parser.add_argument("--sample-seconds", type=float, default=10.0)
    parser.add_argument("--list", action="store_true", help="print the cells and exit")
    parser.add_argument("--baseline-products", type=Path, default=None,
                        help="the products directory of the unchanged tree, whose snmp3NativeProbe --resolve the cell "
                             "mib-tools compares with the probe under test (default: the products under test)")
    parser.add_argument("--rehearsal", action="store_true",
                        help="run only a short bounded set to check the path before a long run")
    args = parser.parse_args()
    if args.rehearsal:
        args.stages = "environment,ordinary,load"
        args.only = REHEARSAL_CELLS
        args.warmup_seconds, args.load_seconds = 30, 60
    stages = set(args.stages.split(","))
    if args.list:
        print("ordinary:", ", ".join(["rec-" + c for c in RECORD_CASES]) + ", record-shutdown, record-startup, record-ca, "
              "supervisor-ioc, qualification, r5-components, spawn-descriptors, r5-operator, native-adapter, config, lifecycle, "
              "request-sizing, getbulk, message-size, recovery, set-contract, library-names, localized-key, module-state, shell-config, mib-names, reply-driven, mib-tools")
        print("controls:", ", ".join(json.loads((HERE / "control-groups.json").read_text())))
        return 0
    if not os.environ.get("EPICS_BASE"):
        os.environ["EPICS_BASE"] = base_path()
    base = base_path()
    args.output.mkdir(mode=0o700)
    matrix = Matrix(args.output.resolve(), args.only, args.timeout, args.prune)
    matrix.baseline = args.baseline_products.resolve() if args.baseline_products else None
    (args.output / "cells.tsv").write_text("")
    env_record = environment_record(base)
    absent = missing_products()
    if absent:
        matrix.record("preconditions", "INCOMPLETE", detail="missing: " + ", ".join(absent))
        (args.output / "summary.json").write_text(json.dumps({"environment": env_record, "counts": {"INCOMPLETE": 1},
                                                              "rehearsal": args.rehearsal}, indent=1) + "\n")
        print("preconditions: required products are missing; build the module and tests/rewrite first", flush=True)
        return 2
    if "environment" in stages:
        (args.output / "environment.json").write_text(json.dumps(env_record, indent=1) + "\n")
        tree = {True: "tree_modified", False: "tree_clean", None: "tree_unverified"}[env_record["tree_modified"]]
        print("environment:", env_record["os_pretty_name"], env_record["kernel"], env_record["commit"][:12] or "no-commit",
              env_record["commit_source"], tree, flush=True)
    do_instrumented = args.instrumented == "yes" or (
        args.instrumented == "auto" and (env_record["os_id"], env_record["os_version_id"]) in INSTRUMENTED_OS)
    if "ordinary" in stages:
        ordinary(matrix, base)
    receipt = None
    tsan_recorded = False
    if "instrumented" in stages or "controls" in stages:
        if do_instrumented:
            receipt = instrumented(matrix) if "instrumented" in stages else None
            if "instrumented" in stages:
                matrix.run("tsan", ["bash", "tests/rewrite/test_tsan.bash", "--output", str(matrix.output / "o-tsan")])
                tsan_recorded = True
            if "controls" in stages:
                if receipt is None and "instrumented" not in stages:
                    matrix.record("controls", "NOT RUN", detail="needs the instrumented stage in the same run")
                elif receipt is None:
                    matrix.record("controls", "NOT RUN", detail="the instrumented build failed")
                else:
                    controls(matrix, receipt)
        else:
            matrix.record("instrumented", "NOT APPLICABLE", detail="policy: instrumented products on Debian 13 and Rocky 8.10 only")
            matrix.record("controls", "NOT APPLICABLE", detail="the control harness needs the instrumented build")
            matrix.record("tsan", "NOT APPLICABLE", detail="policy: instrumented products on Debian 13 and Rocky 8.10 only")
            tsan_recorded = True
    if not tsan_recorded:
        matrix.record("tsan", "NOT RUN", detail="needs the instrumented stage in the same run")
    if "load" in stages:
        load(matrix, args.warmup_seconds, args.load_seconds, args.sample_seconds)
    counts = {}
    for _, status, *_ in matrix.cells:
        counts[status] = counts.get(status, 0) + 1
    (args.output / "summary.json").write_text(json.dumps({"environment": env_record, "counts": counts,
                                                          "rehearsal": args.rehearsal}, indent=1) + "\n")
    print("summary:", ", ".join(f"{k}={v}" for k, v in sorted(counts.items())))
    if counts.get("FAIL", 0):
        return 1
    return 2 if counts.get("INCOMPLETE", 0) else 0


if __name__ == "__main__":
    raise SystemExit(main())
