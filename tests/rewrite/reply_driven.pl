#!/usr/bin/env perl
# Startup writer, record reader and judge of the reply-driven cell. test_reply_driven.bash starts and stops the
# fixture agents, the proxies and the production IOCs; this script writes the startup script and the database of a
# case, drives the IOC shell through a FIFO, keeps what it reads as observation files, and judges the retained
# observations afterwards. Every case has its own IOC and its own agents.
#
# The IOCs of this cell read through subscriptions:
#   snmp3Subscription name session period
#   a record with SCAN "I/O Intr" whose link names a subscription processes when the result of a request of that
#   subscription has arrived, once per result, with the value, alarm and message a record-driven request gives.
# Expected values are literals of these rules:
#   the module sends the next request of a subscription when the period has passed and the earlier request has
#     ended and its records were processed: one request per period with a prompt unit, one per reply with a unit
#     that answers later than the period, and the record is never scanned while it is active;
#   a request without a reply is COMM/INVALID with "no reply" at each attempt, the value stays, and the record is
#     without alarm within 30 s of the return of the unit; another address keeps its period meanwhile;
#   the records of one reply process when it arrives, without the wait for the other requests of the subscription,
#     and every record once in a round;
#   a GET that reaches its deadline after its unit has answered in the session, here its open, leaves the session to
#     the next request, and is not sent again; after the deadline of a SET, and of a GET in whose time the unit did
#     not answer, the next request opens a session;
#   an endpoint whose unit shows another engine ID sends nothing but the reading of system information, shown with
#     the alarm of the state ("engine ID changed: restart IOC") and the value of the responder;
#   the objects of one subscription leave in one request while the request size rules allow, and their records of
#     one PRIO process in the order of PHAS; a subscription whose records have all left the I/O Intr list sends
#     no request;
#   a record with SCAN "I/O Intr" on a session, a record with another SCAN on a subscription, an output record
#     on a subscription and a record of a subscription with a group label are rejected at initialization;
#   a request of a subscription that the queue of its address does not take is READ/INVALID with
#     "request not admitted" on every record of it;
#   a request of a record of a session that the queue of its address does not take, for its count or its bytes,
#     is READ/INVALID with "request not admitted" for an input record and WRITE/INVALID with it for an output
#     record; a request in flight keeps its place in the count until it has ended;
#   a subscription under the name of a session, on an unknown session, or with a period outside 100 to 3600000 ms
#     fails its command.
#   with TSE=-2 a record of a subscription has the time at which the worker received its reply, and a processing
#     without a reply gives it the time of that processing.
#
# The checks of the cases reply-time and reply-time-processing are in the README of this directory, Reply time checks.
#
# Table of checks. "obs" names an observation file of the case; a count of requests is the number of GET requests
# in the log of the agent, taken with the reading it belongs to.
#   check                     case         input                                state read                        expected, source
#   period-prompt-requests    period       20 s between two readings of a       requests at the agent in that     within 1 of elapsed / 0.5 s
#                                          record on a subscription of 500 ms   time
#   period-prompt-counter     period       the same readings                    rise of the counter on the        within 1 of the requests
#                                                                               forward link
#   period-delayed-range      period       the same time, a second address      requests and counter, scaled to   both in 24 to 28 (one per
#                                          whose replies are delayed 750 ms     20 s                              750 ms and processing)
#   period-delayed-equal      period       the same readings                    requests and counter              within 1 of each other
#   period-delayed-severity   period       eleven readings in that time         SEVR of the delayed record        NO_ALARM in every reading
#   period-delayed-lcnt       period       the same readings                    LCNT of the delayed record        0 in every reading
#   loss-away-alarm           loss         eleven readings while the agent is   SEVR, STAT, AMSG                  INVALID COMM no reply
#                                          stopped
#   loss-away-kept            loss         the same readings                    VAL, PACT, UDF                    the value before, 0, 0
#   loss-away-attempts        loss         first and last of those readings     rise of the counter               at least 20 (one per attempt
#                                                                                                                 of 600 ms)
#   loss-other-requests       loss         the same time, a second address      requests at its agent             within 1 of elapsed / 0.5 s
#   loss-other-counter        loss         the same readings                    rise of its counter               within 1 of the requests
#   loss-back                 loss         the agent started again              time to the first reading         within 30 s
#                                                                               without alarm
#   loss-back-value           loss         that reading                         VAL; rise of the counter since    the value before; risen
#                                                                               the last reading away
#   engine-before             engine       SNMPv3, a value record and a system  SEVR and VAL of both              NO_ALARM NO_ALARM -123 -123
#                                          information record on one object
#   engine-value-alarm        engine       the agent returned with another      SEVR, STAT, AMSG of the value     INVALID COMM engine ID
#                                          engine ID and the value 77; 5 s      record                            changed: restart IOC
#   engine-value-kept         engine       after the state settled              VAL of the value record           -123
#   engine-sys-alarm          engine                                            SEVR, STAT, AMSG of the system    INVALID COMM engine ID
#                                                                               information record                changed: restart IOC
#   engine-sys-value          engine                                            VAL of that record                77
#   engine-one-object         engine       the 5 s after the state settled      objects per request at the agent  1 in every request
#   engine-requests-continue  engine       the same time                        requests at the agent             more than 0
#   one-request-datagrams     one-request  three objects of one subscription    request datagrams at the proxy;   equal, at least 3
#                                          through a proxy that logs datagrams  passes of the first record
#   one-request-order         one-request  records with PHAS 2, 0 and 1         passes whose three numbers of a   0
#                                                                               shared counter do not rise in
#                                                                               the order PHAS 0, 1, 2
#   one-request-idle          one-request  the three records taken off the      request datagrams at the proxy    none in 5 s (a subscription
#                                          I/O Intr list by SCAN "Passive"      in the 5 s after that             without a record on its list
#                                                                                                                 sends nothing)
#   each-reply-once           each-reply   records A and B (PHAS 1 and 0) in    counters on the forward links     equal, at least 4, within 1
#                                          one request and C in a second one,
#                                          each reply 400 ms after its request                                    of the rounds at the agent
#   each-reply-order          each-reply   the same rounds                      rounds in which A did not         0
#                                                                               process right after B
#   each-reply-gap            each-reply   the same rounds                      least and largest time from A to  both in 350 to 700 ms (0
#                                                                               C of a round                      when they process together)
#   deadline-late-value       deadline-late  a GET with a deadline of 1000 ms;  SEVR and VAL after 12 s           NO_ALARM -123 (every request
#                                          open 800 ms, reply 400 ms                                              expires when each opens a
#                                                                                                                 session)
#   deadline-late-once        deadline-late  the same time                      objects and requests at the       equal, at least 5; within 1
#                                                                               agent; passes of the record       of the passes
#   deadline-silent-open      deadline-silent  the open is answered and no GET  discoveries and GETs at the       one discovery for two GETs,
#                                          is; deadline 500 ms                  proxy in 12 s                     within 1; at least 8 GETs
#   deadline-silent-once      deadline-silent  the same time                    GETs at the proxy; passes         within 1 of each other
#   deadline-set-alarm        deadline-set  three puts, 4 s apart, on the       SEVR and STAT after each put      INVALID COMM each time (a kept
#                                          timing of deadline-late                                                session answers the second)
#   deadline-set-once         deadline-set  the same puts                       SETs at the agent after each put  1 2 3
#   silence-return-alarm      silence-return  objects A and B in one request     SEVR after 3 s without a reply    INVALID three times, then
#                                          and C in a second one; no request    and 3 s after the return          NO_ALARM three times
#                                          is answered for 3 s
#   silence-return-order      silence-return  the first request that is         objects of it and of the next     1 2
#                                          answered and the one after it        one at the proxy
#   silence-return-next       silence-return  the same requests                 time between them                 at most 0.5 s (the deadline
#                                                                                                                 of 5 s when the worker drops
#                                                                                                                 the second one)
#   first-return-alarm        first-return  objects A, B and C and the object F, which is loaded last and    as silence-return-alarm, for four
#                                          marked first, in requests of two objects; no reply for 3 s          records
#   first-return-order        first-return  the first request that is         objects of it and of the next     1 2 (F alone; 2 2 when the mark
#                                          answered and the one after it        one at the proxy                  is not used)
#   first-return-object       first-return  the same requests                 bytes of the second one more      18 (17 when the first request
#                                                                               than the first one                holds another object than F)
#   first-return-next         first-return  the same requests                 time between them                 at most 0.5 s
#   reject-first-on-session   wrong-records  the word first in a link to a session                                rejected
#   reject-first-beyond-four  wrong-records  five records marked first on one subscription                        the fifth one rejected
#   reject-first-beyond-request  wrong-records  three records marked first on a subscription of a session        the third one rejected
#                                          with maxVarbinds=2
#   reject-intr-on-session    wrong-records  SCAN "I/O Intr", link to a session   "record initialization          rejected
#   reject-scan-on-subscription          SCAN "1 second", link to a           rejected" lines; a valid record   rejected
#                                          subscription                         beside them is not named
#   reject-output-on-subscription        an output record, link to a          (first check)                     rejected
#                                          subscription
#   reject-group-on-subscription         a record with group= in a link to a                                    rejected
#                                          subscription
#   refused-admission         refused      two records of one subscription on   SEVR, STAT, AMSG of both          INVALID READ request not
#                                          an address whose queue takes one                                       admitted, for both
#                                          request
#   refused-session-count     session-count  a record of a session with SCAN      SEVR, STAT, AMSG of that record   INVALID READ request not
#                                          "1 second" on an address whose queue 2 s after its SCAN is set         admitted
#                                          takes one request, held by a record
#                                          of a second session to a port without
#                                          an agent and a timeout of 60 s
#   refused-session-bytes     session-bytes  a record of a session with SCAN      SEVR, STAT, AMSG of that record   INVALID READ request not
#                                          "1 second" on an address whose queue                                   admitted
#                                          takes one byte
#   refused-session-output    session-output  an output record of a session put  SEVR, STAT, AMSG of that record   INVALID WRITE request not
#                                          on an address whose queue takes one                                    admitted
#                                          byte
#   wrong-<name>              wrong-*      one wrong snmp3Subscription line     exit status, standard error,      status 1, the reason line, the
#                                          under "on error break", a marker     marker file                       failed-startup line, no marker,
#                                          line and iocInit after it                                              no initialization
#
# Language level: Perl 5.26 (postfix dereference is the newest construct used).
use strict;
use warnings;
use IO::Socket::INET;
use JSON::PP;
use POSIX qw(strftime);
use Time::HiRes qw(sleep time clock_gettime CLOCK_MONOTONIC CLOCK_REALTIME);

my $USER = 'fixtureUser';
my $OID = '1.3.6.1.4.1.53864.4.1.0';
my $FIRST_OID = '1.3.6.1.4.1.53864.5.7';
# Bytes that a request of the two objects A and B has more than a request of the object F alone: two variable
# bindings of 17 bytes against one of 16, whose object identifier is one byte shorter.
my $FIRST_SHORTER = 18;
my $PERIOD_MS = 500;
my $SLOW_PERIOD_MS = 2000;
my $LONG_TIMEOUT_MS = 600;
my $HOLD_TIMEOUT_MS = 60000;
my $STEP_SECONDS = 15;
my $POLL_SECONDS = 0.02;
my $RETURN_SECONDS = 30;
my $MODE_GET = 160;
my $MODE_SET_ACTION = 2;
my $MIN_GAP_SECONDS = 0.35;
my $MAX_GAP_SECONDS = 0.7;
my $NEXT_SECONDS = 0.5;
my $TIME_READINGS = 4;
my $TIME_ROUNDS = 3;
my $BEFORE = '-123';
my $RESPONDER = '77';
my $STATE_MESSAGE = 'engine ID changed: restart IOC';
# Wrong line of each wrong case and the reason line the module prints for it. SESSION stands for a valid session.
my %WRONG = (
    'subscription-session-name'    => { lines => ['SESSION', "snmp3Subscription W W $PERIOD_MS"], reason => 'snmp3: name defined twice' },
    'subscription-unknown-session' => { lines => ["snmp3Subscription S Nobody $PERIOD_MS"], reason => 'snmp3: session absent' },
    'period-low'                   => { lines => ['SESSION', 'snmp3Subscription S W 99'], reason => 'snmp3: integer option out of range' },
    'period-high'                  => { lines => ['SESSION', 'snmp3Subscription S W 3600001'], reason => 'snmp3: integer option out of range' },
);

sub write_file {
    my ($path, $text) = @_;
    open(my $fh, '>', $path) or die "cannot write $path: $!\n";
    print {$fh} $text or die "cannot write $path: $!\n";
    close($fh) or die "cannot close $path: $!\n";
    return;
}

sub read_file {
    my ($path) = @_;
    open(my $fh, '<', $path) or die "cannot read $path: $!\n";
    local $/;
    my $text = <$fh>;
    close($fh);
    return defined $text ? $text : '';
}

sub encode { return JSON::PP->new->canonical->pretty->encode($_[0]); }

sub command_cases {
    print join(' ', 'period', 'loss', 'engine', 'one-request', 'each-reply', 'reply-time', 'reply-time-processing', 'deadline-late', 'deadline-silent',
        'deadline-set', 'silence-return', 'first-return', 'wrong-records', 'refused', 'session-count', 'session-bytes',
        'session-output', map { "wrong-$_" } sort keys %WRONG), "\n";
    return 0;
}

# Prints a UDP port that was free on the loopback address when the command ran.
sub command_port {
    my $socket = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => 0, Proto => 'udp')
        or die "cannot bind a loopback UDP socket: $!\n";
    print $socket->sockport, "\n";
    close($socket);
    return 0;
}

sub community_options {
    my ($secrets) = @_;
    return "version=2c communityFile=$secrets/community timeoutMs=300 retries=0";
}

# An input record on a subscription with a counter on its forward link.
sub counted {
    my ($name, $target, @fields) = @_;
    return "record(longin, \"$name\") {\n    field(DTYP, \"snmp3\")\n    field(SCAN, \"I/O Intr\")\n"
        . "    field(INP, \"\@$target $OID type=integer\")\n    field(FLNK, \"${name}Count\")\n"
        . join('', map { "    field($_)\n" } @fields) . "}\n"
        . "record(calc, \"${name}Count\") {\n    field(INPA, \"${name}Count\")\n    field(CALC, \"A+1\")\n}\n";
}

sub plain {
    my ($type, $name, $field, $link, @fields) = @_;
    return "record($type, \"$name\") {\n    field(DTYP, \"snmp3\")\n    field($field, \"$link\")\n"
        . join('', map { "    field($_)\n" } @fields) . "}\n";
}

# Writes startup.cmd and records.db of one case into its directory. Arguments after the case: directory, tree
# root, products directory, secrets directory, then the ports the case needs.
sub command_prepare {
    my ($case, $dir, $root, $products, $secrets, @ports) = @_;
    my @head = ("dbLoadDatabase(\"$root/dbd/snmp3Ioc.dbd\")", 'snmp3Ioc_registerRecordDeviceDriver(pdbbase)',
                "snmp3WorkerPath(\"$products/snmp3Worker\")", "snmp3ProbePath(\"$products/snmp3NativeProbe\")");
    my (@lines, $db);
    $db = '';
    if ($case eq 'period') {
        my ($prompt, $delayed) = @ports;
        push @lines, "snmp3Session P 127.0.0.1:$prompt " . community_options($secrets),
            "snmp3Session D [::1]:$delayed version=2c communityFile=$secrets/community timeoutMs=2000 retries=0",
            "snmp3Subscription SP P $PERIOD_MS", "snmp3Subscription SD D $PERIOD_MS";
        $db .= counted('C_Prompt', 'SP') . counted('C_Delayed', 'SD');
    } elsif ($case eq 'loss') {
        my ($first, $second) = @ports;
        # The timeout of the first address is longer than the period, so that its requests without a reply follow
        # each other with no gap: a requester that held the second address back meanwhile would never let it ask.
        push @lines, "snmp3Session A 127.0.0.1:$first version=2c communityFile=$secrets/community timeoutMs=$LONG_TIMEOUT_MS retries=0",
            "snmp3Session B [::1]:$second " . community_options($secrets),
            "snmp3Subscription SA A $PERIOD_MS", "snmp3Subscription SB B $PERIOD_MS";
        $db .= counted('L_In', 'SA') . counted('L_Other', 'SB');
    } elsif ($case eq 'engine') {
        my ($agent) = @ports;
        push @lines, "snmp3Session E 127.0.0.1:$agent version=3 user=$USER securityLevel=authPriv authAlgorithm=SHA "
            . "authSecretFile=$secrets/auth privAlgorithm=AES privSecretFile=$secrets/privacy timeoutMs=300 retries=0",
            "snmp3Subscription SE E $PERIOD_MS";
        $db .= plain('longin', 'E_Value', 'INP', "\@SE $OID type=integer", 'SCAN, "I/O Intr"');
        $db .= plain('longin', 'E_Sys', 'INP', "\@SE $OID type=integer systemInfo", 'SCAN, "I/O Intr"');
    } elsif ($case eq 'one-request') {
        my ($proxy) = @ports;
        push @lines, "snmp3Session O 127.0.0.1:$proxy " . community_options($secrets), "snmp3Subscription SO O $SLOW_PERIOD_MS";
        # The records are loaded in the order A, B, C and carry PHAS 2, 0 and 1: the order of one pass is B, C, A.
        my %phase = (A => 2, B => 0, C => 1);
        my %next = (A => 'O_Check', B => 'O_Passes', C => '');
        $db .= "record(calc, \"O_Seq\") {\n    field(INPA, \"O_Seq\")\n    field(CALC, \"A+1\")\n}\n";
        for my $name (qw(A B C)) {
            $db .= plain('longin', "O_$name", 'INP', "\@SO $OID type=integer", 'SCAN, "I/O Intr"', "PHAS, \"$phase{$name}\"",
                         "FLNK, \"O_Stamp$name\"");
            $db .= "record(calc, \"O_Stamp$name\") {\n    field(INPA, \"O_Seq PP\")\n    field(CALC, \"A\")\n"
                . ($next{$name} ne '' ? "    field(FLNK, \"$next{$name}\")\n" : '') . "}\n";
        }
        $db .= "record(calc, \"O_Passes\") {\n    field(INPA, \"O_Passes\")\n    field(CALC, \"A+1\")\n}\n";
        # Counts the passes in which the three numbers do not rise by one in the order B, C, A.
        $db .= "record(calc, \"O_Check\") {\n    field(INPA, \"O_StampB\")\n    field(INPB, \"O_StampC\")\n"
            . "    field(INPC, \"O_StampA\")\n    field(INPD, \"O_Check\")\n    field(CALC, \"((B=A+1)&&(C=B+1))?D:D+1\")\n}\n";
    } elsif ($case eq 'reply-time') {
        my ($proxy) = @ports;
        push @lines, "snmp3Session T 127.0.0.1:$proxy version=2c communityFile=$secrets/community timeoutMs=1000 retries=0 maxVarbinds=3",
            "snmp3Subscription ST T $SLOW_PERIOD_MS";
        # The first request holds A1, A2 and A0, the second one B1, B2 and B0. A0 and B0 have TSE=0 and process first; the
        # last record of a round, B2, starts the copies of the six time stamps between two counters.
        my %phase = (0 => 0, 1 => 1, 2 => 2);
        my @names = map { my $request = $_; map { "$request$_" } 1, 2, 0 } qw(A B);
        for my $name (@names) {
            my $member = substr($name, 1);
            $db .= plain('longin', "T_$name", 'INP', "\@ST $OID type=integer", 'SCAN, "I/O Intr"', "PHAS, \"$phase{$member}\"",
                         'TSE, "' . ($member ? -2 : 0) . '"', $name eq 'B2' ? 'FLNK, "T_Begin"' : ());
        }
        my @chain = ('T_Begin', (map { "T_Time$_" } @names), 'T_End');
        for my $index (0 .. $#chain) {
            my $name = $chain[$index];
            my $next = $index < $#chain ? "    field(FLNK, \"$chain[$index + 1]\")\n" : '';
            $db .= $name =~ /^T_Time(\w+)$/
                ? "record(stringin, \"$name\") {\n    field(DTYP, \"Soft Timestamp\")\n    field(INP, \"\@%s.%09f\")\n    field(TSEL, \"T_$1.TIME\")\n$next}\n"
                : "record(calc, \"$name\") {\n    field(INPA, \"$name\")\n    field(CALC, \"A+1\")\n$next}\n";
        }
    } elsif ($case eq 'reply-time-processing') {
        my ($proxy) = @ports;
        push @lines, "snmp3Session P 127.0.0.1:$proxy version=2c communityFile=$secrets/community timeoutMs=5000 retries=0",
            "snmp3Subscription SP P 60000";
        $db .= plain('longin', 'P_Value', 'INP', "\@SP $OID type=integer", 'SCAN, "I/O Intr"', 'TSE, "-2"', 'FLNK, "P_Copy"')
            . "record(stringin, \"P_Copy\") {\n    field(DTYP, \"Soft Timestamp\")\n    field(INP, \"\@%s.%09f\")\n    field(TSEL, \"P_Value.TIME\")\n    field(FLNK, \"P_Count\")\n}\n"
            . "record(calc, \"P_Count\") {\n    field(INPA, \"P_Count\")\n    field(CALC, \"A+1\")\n}\n";
    } elsif ($case eq 'each-reply') {
        my ($proxy) = @ports;
        push @lines, "snmp3Session R 127.0.0.1:$proxy version=2c communityFile=$secrets/community timeoutMs=2000 retries=0 maxVarbinds=2",
            "snmp3Subscription SR R $SLOW_PERIOD_MS";
        # A and B fill the first request, C is the second one. Each forward link counts the record; the one of A also
        # keeps its time, and the one of C compares.
        my %phase = (A => 1, B => 0, C => 0);
        for my $name (qw(A B C)) {
            $db .= plain('longin', "R_$name", 'INP', "\@SR $OID type=integer", 'SCAN, "I/O Intr"', "PHAS, \"$phase{$name}\"",
                         "FLNK, \"R_Count$name\"");
            $db .= "record(calc, \"R_Count$name\") {\n    field(INPA, \"R_Count$name\")\n    field(CALC, \"A+1\")\n"
                . "    field(FLNK, \"R_" . { A => 'Order', B => 'Seen', C => 'TimeC' }->{$name} . "\")\n}\n";
        }
        $db .= "record(calc, \"R_Seen\") {\n    field(INPA, \"R_CountA\")\n    field(CALC, \"A\")\n}\n";
        # When A processes, B has seen the count of A before this pass and has the same count.
        $db .= "record(calc, \"R_Order\") {\n    field(INPA, \"R_CountA\")\n    field(INPB, \"R_Seen\")\n    field(INPC, \"R_CountB\")\n"
            . "    field(INPD, \"R_Order\")\n    field(CALC, \"(A=B+1&&A=C)?D:D+1\")\n    field(FLNK, \"R_TimeA\")\n}\n";
        for my $name (qw(A C)) {
            $db .= "record(ai, \"R_Time$name\") {\n    field(DTYP, \"Soft Timestamp\")\n    field(INP, \"\@\")\n"
                . ($name eq 'C' ? "    field(FLNK, \"R_Gap\")\n" : '') . "}\n";
        }
        $db .= "record(calc, \"R_Gap\") {\n    field(INPA, \"R_TimeC\")\n    field(INPB, \"R_TimeA\")\n    field(CALC, \"A-B\")\n"
            . "    field(FLNK, \"R_GapMin\")\n}\n";
        $db .= "record(calc, \"R_GapMin\") {\n    field(INPA, \"R_Gap\")\n    field(INPB, \"R_GapMin\")\n    field(INPC, \"R_CountC\")\n"
            . "    field(CALC, \"(C=1||A<B)?A:B\")\n    field(PREC, \"3\")\n    field(FLNK, \"R_GapMax\")\n}\n";
        $db .= "record(calc, \"R_GapMax\") {\n    field(INPA, \"R_Gap\")\n    field(INPB, \"R_GapMax\")\n    field(INPC, \"R_CountC\")\n"
            . "    field(CALC, \"(C=1||A>B)?A:B\")\n    field(PREC, \"3\")\n}\n";
    } elsif ($case eq 'silence-return') {
        my ($proxy) = @ports;
        push @lines, "snmp3Session Q 127.0.0.1:$proxy " . community_options($secrets) . ' maxVarbinds=2', "snmp3Subscription SQ Q $PERIOD_MS";
        $db .= plain('longin', "Q_$_", 'INP', "\@SQ $OID type=integer", 'SCAN, "I/O Intr"') for qw(A B C);
    } elsif ($case eq 'first-return') {
        my ($proxy) = @ports;
        # A, B and C fill two requests of two objects with F, which is loaded last and marked: F and A, then B and C.
        push @lines, "snmp3Session Q 127.0.0.1:$proxy " . community_options($secrets) . ' maxVarbinds=2', "snmp3Subscription SQ Q $PERIOD_MS";
        $db .= plain('longin', "Q_$_", 'INP', "\@SQ $OID type=integer", 'SCAN, "I/O Intr"') for qw(A B C);
        # The object of F has one byte less in a request than the object of the others, which tells its request apart.
        $db .= plain('longin', 'Q_F', 'INP', "\@SQ $FIRST_OID type=integer first", 'SCAN, "I/O Intr"');
    } elsif ($case =~ /^deadline-(late|silent|set)$/) {
        my $kind = $1;
        my ($proxy) = @ports;
        push @lines, "snmp3Session K 127.0.0.1:$proxy version=3 user=$USER securityLevel=authPriv authAlgorithm=SHA "
            . "authSecretFile=$secrets/auth privAlgorithm=AES privSecretFile=$secrets/privacy timeoutMs=2000 retries=1";
        push @lines, "snmp3Subscription SK K $PERIOD_MS" if $kind ne 'set';
        # The deadline of the request is the one of its record. The timeout is longer, so a request that the library
        # still holds would be sent again within the time of the case.
        my $deadline = $kind eq 'silent' ? 500 : 1000;
        $db .= $kind eq 'set' ? plain('longout', 'K_Out', 'OUT', "\@K $OID type=integer deadline_ms=$deadline")
            : counted('K_In', 'SK') =~ s/type=integer/type=integer deadline_ms=$deadline/r;
    } elsif ($case eq 'wrong-records') {
        my ($agent) = @ports;
        push @lines, "snmp3Session W 127.0.0.1:$agent " . community_options($secrets), "snmp3Subscription SW W 1000";
        $db .= plain('longin', 'X_IntrSession', 'INP', "\@W $OID type=integer", 'SCAN, "I/O Intr"');
        $db .= plain('longin', 'X_ScanSubscription', 'INP', "\@SW $OID type=integer", 'SCAN, "1 second"');
        $db .= plain('longout', 'X_OutSubscription', 'OUT', "\@SW $OID type=integer");
        $db .= plain('longin', 'X_GroupSubscription', 'INP', "\@SW $OID type=integer group=G", 'SCAN, "I/O Intr"');
        $db .= plain('longin', 'X_Good', 'INP', "\@SW $OID type=integer", 'SCAN, "I/O Intr"');
        $db .= plain('longin', 'X_FirstSession', 'INP', "\@W $OID type=integer first", 'SCAN, "1 second"');
        # A subscription takes four marked records and no fifth one.
        push @lines, 'snmp3Subscription SM W 1000';
        $db .= plain('longin', "X_Mark$_", 'INP', "\@SM $OID type=integer first", 'SCAN, "I/O Intr"') for 1 .. 5;
        # A session of two objects a request takes two marked records on a subscription and no third one.
        push @lines, "snmp3Session V 127.0.0.1:$agent " . community_options($secrets) . ' maxVarbinds=2', 'snmp3Subscription SV V 1000';
        $db .= plain('longin', "X_Small$_", 'INP', "\@SV $OID type=integer first", 'SCAN, "I/O Intr"') for 1 .. 3;
    } elsif ($case eq 'refused') {
        my ($agent) = @ports;
        # The queue of the address takes one request, and the subscription asks for two objects at once.
        push @lines, "snmp3Session R 127.0.0.1:$agent " . community_options($secrets), "snmp3Subscription SR R $PERIOD_MS",
            'snmp3QueueLimit("127.0.0.1",1,1048576)';
        $db .= plain('longin', "F_$_", 'INP', "\@SR $OID type=integer", 'SCAN, "I/O Intr"') for 1, 2;
    } elsif ($case eq 'session-count') {
        my ($agent, $silent) = @ports;
        # The queue of the address takes one request. The record of the second session asks a port without an
        # agent and keeps that place for its long timeout; the record of the first session is then refused.
        push @lines, "snmp3Session C 127.0.0.1:$agent " . community_options($secrets),
            "snmp3Session H 127.0.0.1:$silent version=2c communityFile=$secrets/community timeoutMs=$HOLD_TIMEOUT_MS retries=0",
            'snmp3QueueLimit("127.0.0.1",1,1048576)';
        $db .= plain('longin', 'C_Hold', 'INP', "\@H $OID type=integer", 'SCAN, "Passive"');
        $db .= plain('longin', 'C_In', 'INP', "\@C $OID type=integer", 'SCAN, "Passive"');
    } elsif ($case eq 'session-bytes') {
        my ($agent) = @ports;
        # The queue of the address takes one byte, less than the charge of any request.
        push @lines, "snmp3Session B 127.0.0.1:$agent " . community_options($secrets), 'snmp3QueueLimit("127.0.0.1",1024,1)';
        $db .= plain('longin', 'B_In', 'INP', "\@B $OID type=integer", 'SCAN, "1 second"');
    } elsif ($case eq 'session-output') {
        my ($agent) = @ports;
        push @lines, "snmp3Session W 127.0.0.1:$agent " . community_options($secrets), 'snmp3QueueLimit("127.0.0.1",1024,1)';
        $db .= plain('longout', 'W_Out', 'OUT', "\@W $OID type=integer");
    } elsif ($case =~ /^wrong-(.+)$/) {
        my $spec = $WRONG{$1} or die "unknown wrong case $case\n";
        my ($agent) = @ports;
        for my $line ($spec->{lines}->@*) {
            push @lines, $line eq 'SESSION' ? "snmp3Session W 127.0.0.1:$agent " . community_options($secrets) : $line;
        }
        push @lines, "echo reached > $dir/marker";
    } else {
        die "unknown case $case\n";
    }
    write_file("$dir/records.db", $db);
    write_file("$dir/startup.cmd", join("\n", 'on error break', @head, @lines,
                                        ($db ne '' ? ("dbLoadRecords(\"$dir/records.db\")") : ()), 'iocInit') . "\n");
    return 0;
}

sub next_number {
    my ($dir) = @_;
    my $path = "$dir/sequence";
    my $number = -s $path ? read_file($path) + 1 : 1;
    write_file($path, "$number\n");
    return $number;
}

sub open_run {
    my ($dir) = @_;
    mkdir "$dir/steps" if !-d "$dir/steps";
    open(my $fifo, '>', "$dir/ioc.stdin") or die "cannot open $dir/ioc.stdin: $!\n";
    $fifo->autoflush(1);
    return { dir => $dir, fifo => $fifo };
}

# Sends shell lines to the IOC and waits until it has executed all of them: the last line writes a marker file
# through the output redirection of the IOC shell, which runs its lines in order.
sub shell {
    my ($run, @lines) = @_;
    my $marker = sprintf('%s/steps/%06d.done', $run->{dir}, next_number($run->{dir}));
    my $fifo = $run->{fifo};
    print {$fifo} map { "$_\n" } @lines, "echo done > $marker";
    my $end = time + $STEP_SECONDS;
    until (-s $marker) {
        time < $end or die "the IOC did not execute a step within $STEP_SECONDS s\n";
        sleep $POLL_SECONDS;
    }
    return;
}

# Reads fields of records in one step and returns the printed values in the order asked. A record or field the
# IOC does not hold reads as "none", so that its check fails with that value.
sub fields {
    my ($run, @names) = @_;
    my $base = sprintf('%s/steps/%06d', $run->{dir}, next_number($run->{dir}));
    shell($run, map { "dbgf \"$names[$_]\" > $base-$_.txt" } 0 .. $#names);
    return map {
        my $text = read_file("$base-$_.txt");
        my $value = 'none';
        if ($text =~ /^DB[FR]_\w+:\s*(.*?)\s*$/m) {
            $value = $1;
            $value = $1 if $value =~ /^"(.*)"$/ || $value =~ /^(\S+) = 0x[0-9a-fA-F]+$/;
        }
        $value;
    } 0 .. $#names;
}

# The GET requests in the log of an agent: the number of requests, the number of objects they asked for, and the
# largest number of objects in one request, and the number of SETs of one object. For the log of a proxy: the number of
# GET request datagrams, of engine discoveries and of other requests, the read of the message size not counted.
sub log_counts {
    my ($path) = @_;
    my (%objects, $datagrams, $sets, $discoveries, $sealed);
    $datagrams = $sets = $discoveries = $sealed = 0;
    for my $line (split /\n/, -e $path ? read_file($path) : '') {
        next if $line !~ /^\{/;
        my $event = eval { decode_json($line) } or next;
        if (($event->{event} // '') eq 'agent_handler' && ($event->{mode} // 0) == $MODE_GET) {
            $objects{ $event->{request_id} }++;
        } elsif (($event->{event} // '') eq 'agent_handler' && ($event->{mode} // -1) == $MODE_SET_ACTION) {
            $sets++;
        } elsif (($event->{event} // '') eq 'fault_request') {
            # The command of an encrypted request is not visible; a request is then told from a discovery only.
            $datagrams++ if ($event->{command} // 0) == $MODE_GET;
            if ($event->{discovery}) { $discoveries++; }
            else { $sealed++; }
        }
    }
    my ($total, $largest) = (0, 0);
    for my $count (values %objects) {
        $total += $count;
        $largest = $count if $count > $largest;
    }
    return { requests => scalar(keys %objects), objects => $total, largest => $largest, datagrams => $datagrams,
             sets => $sets, discoveries => $discoveries, sealed => $sealed };
}

# Keeps the named fields, the counts of the named logs and the lines of the runtime report as the observation
# LABEL. A word NAME=PATH names a log; the counts are taken right after the fields were read.
# usage: observe DIR LABEL [NAME=PATH]... FIELD...
sub command_observe {
    my ($dir, $label, @rest) = @_;
    my (%logs, @names);
    for my $word (@rest) {
        if ($word =~ /^(\w+)=(.+)$/) { $logs{$1} = $2; }
        else { push @names, $word; }
    }
    my $run = open_run($dir);
    my %observation = (label => $label, utc => strftime('%Y-%m-%dT%H:%M:%SZ', gmtime), fields => {}, logs => {});
    my @values = @names ? fields($run, @names) : ();
    $observation{mono} = clock_gettime(CLOCK_MONOTONIC);
    @{ $observation{fields} }{@names} = @values;
    $observation{logs}{$_} = log_counts($logs{$_}) for keys %logs;
    my $stdout = "$dir/ioc.stdout";
    my $offset = -s $stdout;
    shell($run, 'snmp3RuntimeReport');
    my $end = time + $STEP_SECONDS;
    my $text = '';
    until ($text =~ /^snmp3 loop: /m) {
        time < $end or die "the report did not reach the standard output file within $STEP_SECONDS s\n";
        sleep $POLL_SECONDS;
        $text = substr(read_file($stdout), $offset);
    }
    $observation{report} = [grep { /^snmp3 / } split /\n/, $text];
    close($run->{fifo});
    write_file("$dir/observe-$label.json", encode(\%observation));
    return 0;
}

# Sends shell lines to the IOC and waits until it has executed them.
# usage: send DIR LINE...
sub command_send {
    my ($dir, @lines) = @_;
    my $run = open_run($dir);
    shell($run, @lines);
    close($run->{fifo});
    return 0;
}

# Waits until a field has changed since the command began and holds at least MINIMUM, or the bound has passed.
# usage: await DIR FIELD MINIMUM SECONDS
sub command_await {
    my ($dir, $field, $minimum, $seconds) = @_;
    my $run = open_run($dir);
    my ($first) = fields($run, $field);
    my $end = time + $seconds;
    while (time < $end) {
        my ($value) = fields($run, $field);
        last if $value ne $first && $value =~ /^-?\d+/ && $value >= $minimum;
        sleep $POLL_SECONDS;
    }
    close($run->{fifo});
    return 0;
}

my @checks;

sub check {
    my ($name, $actual, $expected) = @_;
    my $passed = (defined $actual && $actual eq $expected) ? 1 : 0;
    push @checks, { name => $name, passed => $passed ? JSON::PP::true : JSON::PP::false,
                    actual => $actual, expected => $expected };
    printf "%s %s actual=[%s] expected=[%s]\n", $passed ? 'PASS' : 'FAIL', $name,
        defined $actual ? $actual : 'undefined', $expected;
    return;
}

sub observation {
    my ($dir, $label) = @_;
    my $path = "$dir/observe-$label.json";
    return -s $path ? decode_json(read_file($path)) : undef;
}

sub observations {
    my ($dir, $prefix) = @_;
    return map { decode_json(read_file($_)) } sort glob("$dir/observe-$prefix-*.json");
}

sub plain_lines {
    my ($path) = @_;
    my @lines = -e $path ? split(/\n/, read_file($path)) : ();
    s/\e\[[0-9;]*m//g for @lines;
    return @lines;
}

# What explains a missing observation: the IOC ended during its startup, with the first line that names a fault.
sub startup_fault {
    my ($dir) = @_;
    return undef if !-e "$dir/ioc-ended";
    my @lines = grep { /not registered|not found|^snmp3: / } plain_lines("$dir/ioc.stderr"), plain_lines("$dir/ioc.stdout");
    return 'IOC ended during startup: ' . (@lines ? $lines[0] : 'no fault line');
}

sub missing {
    my ($dir, $what) = @_;
    return startup_fault($dir) // "no observation $what";
}

sub field_of {
    my ($obs, @names) = @_;
    return join(' ', map { $obs->{fields}{$_} // 'none' } @names);
}

# The rise of a numeric field, or of a count of a log, between two observations.
sub rise {
    my ($first, $last, $field) = @_;
    my ($a, $b) = ($first->{fields}{$field}, $last->{fields}{$field});
    return (defined $a && defined $b && $a =~ /^-?\d+/ && $b =~ /^-?\d+/) ? $b - $a : undef;
}

sub log_rise {
    my ($first, $last, $log, $key) = @_;
    my ($a, $b) = ($first->{logs}{$log}{$key}, $last->{logs}{$log}{$key});
    return (defined $a && defined $b) ? $b - $a : undef;
}

sub within_one {
    my ($value, $target) = @_;
    return defined $value && abs($value - $target) <= 1;
}

# Requests against the period, and the counter against the requests, between the first and the last reading.
sub judge_rate {
    my ($names, $first, $last, $log, $counter) = @_;
    my $elapsed = $last->{mono} - $first->{mono};
    my $expected = $elapsed / ($PERIOD_MS / 1000);
    my $requests = log_rise($first, $last, $log, 'requests');
    my $counted = rise($first, $last, $counter);
    check($names->[0], within_one($requests, $expected) ? 'within 1 of elapsed / 0.5 s'
          : sprintf('%s requests in %.2f s', $requests // 'no', $elapsed), 'within 1 of elapsed / 0.5 s');
    check($names->[1], (defined $counted && within_one($counted, $requests // -9)) ? 'within 1 of the requests'
          : sprintf('counter %s, requests %s', $counted // 'none', $requests // 'none'), 'within 1 of the requests');
    printf "INFO %s: %s requests and a counter rise of %s in %.2f s\n", $names->[0], $requests // 'no', $counted // 'none', $elapsed;
    return;
}

sub judge_period {
    my ($dir) = @_;
    my @readings = observations($dir, 'reading');
    if (@readings < 2) {
        check($_, missing($dir, 'reading'), 'observed') for qw(period-prompt-requests period-prompt-counter
            period-delayed-range period-delayed-equal period-delayed-severity period-delayed-lcnt);
        return;
    }
    my ($first, $last) = @readings[0, -1];
    judge_rate(['period-prompt-requests', 'period-prompt-counter'], $first, $last, 'prompt', 'C_PromptCount');
    my $elapsed = $last->{mono} - $first->{mono};
    my $requests = log_rise($first, $last, 'delayed', 'requests');
    my $counted = rise($first, $last, 'C_DelayedCount');
    my @scaled = map { defined $_ ? $_ * 20 / $elapsed : -1 } $requests, $counted;
    check('period-delayed-range', (!grep { $_ < 24 || $_ > 28 } @scaled) ? 'both in 24 to 28'
          : sprintf('requests %.1f, counter %.1f per 20 s', @scaled), 'both in 24 to 28');
    check('period-delayed-equal', (defined $counted && within_one($counted, $requests // -9)) ? 'within 1 of each other'
          : sprintf('requests %s, counter %s', $requests // 'none', $counted // 'none'), 'within 1 of each other');
    printf "INFO period-delayed: %s requests and a counter rise of %s in %.2f s\n", $requests // 'no', $counted // 'none', $elapsed;
    my %severity = map { ($_->{fields}{'C_Delayed.SEVR'} // 'none') => 1 } @readings;
    check('period-delayed-severity', join(' ', sort keys %severity), 'NO_ALARM');
    my %lcnt = map { ($_->{fields}{'C_Delayed.LCNT'} // 'none') => 1 } @readings;
    check('period-delayed-lcnt', join(' ', sort keys %lcnt), '0');
    return;
}

sub judge_loss {
    my ($dir) = @_;
    my $before = observation($dir, 'before');
    my @away = observations($dir, 'away');
    my @back = observations($dir, 'back');
    my @names = qw(loss-away-alarm loss-away-kept loss-away-attempts loss-other-requests loss-other-counter loss-back
                   loss-back-value);
    if (!defined $before || @away < 2) {
        check($_, missing($dir, 'away'), 'observed') for @names;
        return;
    }
    my %alarm = map { field_of($_, 'L_In.SEVR', 'L_In.STAT', 'L_In.AMSG') => 1 } @away;
    check('loss-away-alarm', join(' | ', sort keys %alarm), 'INVALID COMM no reply');
    my $value = $before->{fields}{'L_In'} // 'none';
    my %kept = map { field_of($_, 'L_In', 'L_In.PACT', 'L_In.UDF') => 1 } @away;
    check('loss-away-kept', join(' | ', sort keys %kept), "$value 0 0");
    my $attempts = rise($away[0], $away[-1], 'L_InCount');
    check('loss-away-attempts', (defined $attempts && $attempts >= 20) ? 'at least 20' : 'counter rise ' . ($attempts // 'none'),
          'at least 20');
    judge_rate(['loss-other-requests', 'loss-other-counter'], $away[0], $away[-1], 'other', 'L_OtherCount');
    my %marks = -s "$dir/marks.jsonl" ? (map { my $m = decode_json($_); ($m->{name} => $m->{mono}) }
                                         grep { /\S/ } split /\n/, read_file("$dir/marks.jsonl")) : ();
    my ($first) = grep { ($_->{fields}{'L_In.SEVR'} // '') eq 'NO_ALARM' } @back;
    my $actual = 'never';
    if (defined $first && defined $marks{returned}) {
        my $elapsed = $first->{mono} - $marks{returned};
        $actual = $elapsed <= $RETURN_SECONDS ? "within $RETURN_SECONDS s" : sprintf('after %.1f s', $elapsed);
    }
    check('loss-back', $actual, "within $RETURN_SECONDS s");
    my $risen = defined $first ? rise($away[-1], $first, 'L_InCount') : undef;
    check('loss-back-value', defined $first ? join(' ', $first->{fields}{'L_In'} // 'none', ($risen // 0) > 0 ? 'risen' : 'not risen')
          : 'never', "$value risen");
    return;
}

sub judge_engine {
    my ($dir) = @_;
    my ($before, $settled, $after) = map { observation($dir, $_) } qw(before settled after);
    check('engine-before', defined $before ? field_of($before, 'E_Value.SEVR', 'E_Sys.SEVR', 'E_Value', 'E_Sys') : missing($dir, 'before'),
          "NO_ALARM NO_ALARM $BEFORE $BEFORE");
    my @names = qw(engine-value-alarm engine-value-kept engine-sys-alarm engine-sys-value engine-one-object engine-requests-continue);
    if (!defined $settled || !defined $after) {
        check($_, missing($dir, 'after the state settled'), 'observed') for @names;
        return;
    }
    check('engine-value-alarm', field_of($after, 'E_Value.SEVR', 'E_Value.STAT', 'E_Value.AMSG'), "INVALID COMM $STATE_MESSAGE");
    check('engine-value-kept', field_of($after, 'E_Value'), $BEFORE);
    check('engine-sys-alarm', field_of($after, 'E_Sys.SEVR', 'E_Sys.STAT', 'E_Sys.AMSG'), "INVALID COMM $STATE_MESSAGE");
    check('engine-sys-value', field_of($after, 'E_Sys'), $RESPONDER);
    my $requests = log_rise($settled, $after, 'returned', 'requests');
    my $objects = log_rise($settled, $after, 'returned', 'objects');
    check('engine-one-object', (defined $requests && $requests > 0 && $objects == $requests) ? '1 in every request'
          : sprintf('%s objects in %s requests', $objects // 'no', $requests // 'no'), '1 in every request');
    check('engine-requests-continue', ($requests // 0) > 0 ? 'more than 0' : '0', 'more than 0');
    return;
}

sub judge_one_request {
    my ($dir) = @_;
    my $obs = observation($dir, 'passes');
    if (!defined $obs) {
        check($_, missing($dir, 'passes'), 'observed') for qw(one-request-datagrams one-request-order one-request-idle);
        return;
    }
    my $passes = $obs->{fields}{'O_Passes'} // 'none';
    my $datagrams = $obs->{logs}{proxy}{datagrams} // 'none';
    check('one-request-datagrams', ($passes =~ /^\d+$/ && $passes >= 3 && $datagrams eq $passes) ? 'equal, at least 3'
          : "datagrams $datagrams, passes $passes", 'equal, at least 3');
    check('one-request-order', field_of($obs, 'O_Check'), '0');
    my ($first, $last) = map { observation($dir, $_) } qw(idle-1 idle-2);
    my $more = (defined $first && defined $last) ? log_rise($first, $last, 'proxy', 'datagrams') : undef;
    check('one-request-idle', !defined $more ? missing($dir, 'idle') : $more == 0 ? 'none in 5 s' : "$more in 5 s", 'none in 5 s');
    return;
}

# Seconds and nanoseconds as a number of nanoseconds; undefined for another text.
sub nanoseconds {
    my ($text) = @_;
    return defined $text && $text =~ /^(\d+)\.(\d{9})$/ ? $1 * 1_000_000_000 + $2 : undef;
}

# Writes the offset of the wall clock to the monotonic clock in nanoseconds, from the narrowest of 50 readings, as the file
# offset-LABEL of the case.
# usage: offset DIR LABEL
sub command_offset {
    my ($dir, $label) = @_;
    my ($offset, $narrowest);
    for (1 .. 50) {
        my $before = clock_gettime(CLOCK_MONOTONIC);
        my $wall = clock_gettime(CLOCK_REALTIME);
        my $after = clock_gettime(CLOCK_MONOTONIC);
        next if defined $narrowest && $after - $before >= $narrowest;
        $narrowest = $after - $before;
        $offset = $wall - ($before + $after) / 2;
    }
    write_file("$dir/offset-$label", sprintf("%.0f\n", $offset * 1e9));
    return 0;
}

sub judge_reply_time {
    my ($dir) = @_;
    if (!-s "$dir/offset-after") {
        check($_, missing($dir, 'round-1'), 'observed')
            for qw(subscription-request-one-time subscription-requests-differ subscription-time-within-bounds);
        return;
    }
    my ($low, $high) = sort { $a <=> $b } map { my $text = read_file("$dir/offset-$_"); chomp $text; $text } qw(before after);
    # The replies of the application requests at the proxy, two for each round.
    my @replies = map { $_->{monotonic_ns} } grep { ($_->{event} // '') eq 'fault_response' }
        map { decode_json($_) } grep { /^\{/ } split /\n/, read_file("$dir/proxy.stdout");
    my ($rounds, $one, $differ, $within) = (0, 0, 0, 0);
    for my $number (1 .. $TIME_READINGS) {
        my $obs = observation($dir, "round-$number") or next;
        my $fields = $obs->{fields};
        my ($begin, $end) = map { $fields->{$_} // 'none' } qw(T_Begin T_End);
        # A round that began while the fields were read is not judged.
        next if $begin ne $end || $begin !~ /^\d+$/ || $begin < 1;
        my %time = map { $_ => nanoseconds($fields->{"T_Time$_"}) } qw(A0 A1 A2 B0 B1 B2);
        next if grep { !defined } values %time;
        $rounds++;
        $one++ if $time{A1} == $time{A2} && $time{B1} == $time{B2};
        $differ++ if $time{A1} != $time{B1} && $time{A2} != $time{B2};
        my %reply = (A => $replies[2 * $begin - 2], B => $replies[2 * $begin - 1]);
        $within++ if !grep {
            my $request = $_;
            !defined $reply{$request} || grep { $time{"$request$_"} < $reply{$request} + $low || $time{"$request$_"} > $time{"${request}0"} } 1, 2;
        } qw(A B);
    }
    my $all = "in all rounds, at least $TIME_ROUNDS";
    my $result = sub { my ($count) = @_; return $rounds >= $TIME_ROUNDS && $count == $rounds ? $all : "in $count of $rounds rounds" };
    check('subscription-request-one-time', $result->($one), $all);
    check('subscription-requests-differ', $result->($differ), $all);
    check('subscription-time-within-bounds', $result->($within), $all);
    return;
}

# The time of a processing without a reply: the copy of TIME after a put to PROC, the wall clock before the put and after
# the reading that follows it, and the requests of the agent at both readings.
sub judge_reply_time_processing {
    my ($dir) = @_;
    my ($before, $after) = map { observation($dir, $_) } qw(before after);
    my $expected = 'one processing, one request, the time of the put';
    my $actual = missing($dir, 'before, after or the wall clock');
    if (defined $before && defined $after && -s "$dir/put-before" && -s "$dir/put-after") {
        my $time = nanoseconds($after->{fields}{'P_Copy'});
        my ($low, $high) = map { my $text = read_file("$dir/put-$_"); chomp $text; $text } qw(before after);
        my ($rose, $requests) = (rise($before, $after, 'P_Count'), $after->{logs}{agent}{requests});
        $actual = join(', ',
            ($rose // 0) == 1 ? 'one processing' : 'processings rose by ' . ($rose // 'none'),
            $requests == 1 && $before->{logs}{agent}{requests} == 1 ? 'one request' : "$requests requests",
            !defined $time ? 'no time' : $time < $low ? ($low - $time) . ' ns before the put' :
            $time > $high ? ($time - $high) . ' ns after the reading' : 'the time of the put');
    }
    check('subscription-processing-without-reply-time-current', $actual, $expected);
    return;
}

sub judge_each_reply {
    my ($dir) = @_;
    my $obs = observation($dir, 'rounds');
    if (!defined $obs) {
        check($_, missing($dir, 'rounds'), 'observed') for qw(each-reply-once each-reply-order each-reply-gap);
        return;
    }
    my @counts = map { $obs->{fields}{"R_Count$_"} // 'none' } qw(A B C);
    # A round is two requests at the agent; the next round can have begun before the records were read.
    my $rounds = $obs->{logs}{agent}{requests} / 2;
    check('each-reply-once', ($counts[0] =~ /^\d+$/ && $counts[0] >= 4 && (!grep { $_ ne $counts[0] } @counts) &&
                              within_one($counts[0], $rounds)) ? 'equal, at least 4, the rounds'
          : "counters @counts, $rounds rounds", 'equal, at least 4, the rounds');
    check('each-reply-order', field_of($obs, 'R_Order'), '0');
    my @gaps = map { $obs->{fields}{$_} // 'none' } qw(R_GapMin R_GapMax);
    check('each-reply-gap', (!grep { !/^-?[\d.]+(?:e[-+]?\d+)?$/i || $_ < $MIN_GAP_SECONDS || $_ > $MAX_GAP_SECONDS } @gaps) ? 'both in 350 to 700 ms'
          : "least $gaps[0] s, largest $gaps[1] s", 'both in 350 to 700 ms');
    printf "INFO each-reply: %s rounds, C processed %s to %s s after A\n", $counts[2], @gaps;
    return;
}

sub judge_deadline_late {
    my ($dir) = @_;
    my $obs = observation($dir, 'late');
    if (!defined $obs) {
        check($_, missing($dir, 'late'), 'observed') for qw(deadline-late-value deadline-late-once);
        return;
    }
    check('deadline-late-value', field_of($obs, 'K_In.SEVR', 'K_In'), "NO_ALARM $BEFORE");
    my ($requests, $objects) = @{ $obs->{logs}{agent} }{qw(requests objects)};
    my $passes = $obs->{fields}{'K_InCount'};
    check('deadline-late-once', ($requests >= 5 && $objects == $requests && within_one($passes, $requests)) ? 'equal, at least 5, the passes'
          : sprintf('%s objects in %s requests, %s passes', $objects, $requests, $passes // 'none'), 'equal, at least 5, the passes');
    return;
}

sub judge_deadline_silent {
    my ($dir) = @_;
    my $obs = observation($dir, 'silent');
    if (!defined $obs) {
        check($_, missing($dir, 'silent'), 'observed') for qw(deadline-silent-open deadline-silent-once);
        return;
    }
    my ($gets, $discoveries) = @{ $obs->{logs}{proxy} }{qw(sealed discoveries)};
    my $passes = $obs->{fields}{'K_InCount'};
    check('deadline-silent-open', ($gets >= 8 && abs(2 * $discoveries - $gets) <= 2) ? 'one discovery for two GETs, at least 8 GETs'
          : "$discoveries discoveries, $gets GETs", 'one discovery for two GETs, at least 8 GETs');
    check('deadline-silent-once', within_one($passes, $gets) ? 'within 1 of each other' : sprintf('%s GETs, %s passes', $gets, $passes // 'none'),
          'within 1 of each other');
    printf "INFO deadline-silent: %s GETs, %s discoveries, %s passes\n", $gets, $discoveries, $passes // 'no';
    return;
}

sub judge_deadline_set {
    my ($dir) = @_;
    my @puts = map { observation($dir, "put-$_") } 1 .. 3;
    if (grep { !defined $_ } @puts) {
        check($_, missing($dir, 'put'), 'observed') for qw(deadline-set-alarm deadline-set-once);
        return;
    }
    check('deadline-set-alarm', join(' | ', map { field_of($_, 'K_Out.SEVR', 'K_Out.STAT') } @puts), join(' | ', ('INVALID COMM') x 3));
    check('deadline-set-once', join(' ', map { $_->{logs}{agent}{sets} } @puts), '1 2 3');
    return;
}

sub judge_silence_return {
    my ($dir, $name, @records) = @_;
    my @seen = map { observation($dir, $_) } qw(silent returned);
    check("$name-alarm", (grep { !defined $_ } @seen) ? missing($dir, 'silent or returned')
          : join(' | ', map { field_of($_, map { "Q_$_.SEVR" } @records) } @seen),
          join(' | ', join(' ', ('INVALID') x @records), join(' ', ('NO_ALARM') x @records)));
    # The request whose response is the first one that passes after a dropped one, and the request after it.
    my (@requests, $dropped, $answered);
    for my $event (map { decode_json($_) } grep { /^\{/ } plain_lines("$dir/proxy.stdout")) {
        if ($event->{event} eq 'fault_request') { push @requests, $event; }
        elsif ($event->{event} eq 'fault_controlled' && $event->{mode} eq 'drop-all') { $dropped = 1; }
        elsif ($event->{event} eq 'fault_controlled' && $dropped) { $answered //= $event; }
    }
    my ($place) = grep { defined $answered && $requests[$_]{request_id} == $answered->{request_id} } 0 .. $#requests;
    if (!defined $place || $place == $#requests) {
        check($_, 'no request after the first answered one', 'observed') for "$name-order", "$name-next", ($name eq 'first-return' ? "$name-object" : ());
        return;
    }
    my ($first, $next) = @requests[$place, $place + 1];
    check("$name-order", "$first->{varbinds} $next->{varbinds}", '1 2');
    check("$name-object", $next->{length} - $first->{length}, $FIRST_SHORTER) if $name eq 'first-return';
    my $gap = ($next->{monotonic_ns} - $first->{monotonic_ns}) / 1e9;
    check("$name-next", $gap <= $NEXT_SECONDS ? "at most $NEXT_SECONDS s" : sprintf('%.2f s', $gap), "at most $NEXT_SECONDS s");
    return;
}

sub judge_wrong_records {
    my ($dir) = @_;
    my %rejected = map { /^snmp3: record initialization rejected: (\S+)$/ ? ($1 => 1) : () } plain_lines("$dir/ioc.stderr");
    my $fault = startup_fault($dir);
    my $good = $rejected{X_Good} ? ', the valid record rejected' : '';
    check('reject-intr-on-session', $fault // (($rejected{X_IntrSession} ? 'rejected' : 'accepted') . $good), 'rejected');
    check('reject-scan-on-subscription', $fault // ($rejected{X_ScanSubscription} ? 'rejected' : 'accepted'), 'rejected');
    check('reject-output-on-subscription', $fault // ($rejected{X_OutSubscription} ? 'rejected' : 'accepted'), 'rejected');
    check('reject-group-on-subscription', $fault // ($rejected{X_GroupSubscription} ? 'rejected' : 'accepted'), 'rejected');
    check('reject-first-on-session', $fault // ($rejected{X_FirstSession} ? 'rejected' : 'accepted'), 'rejected');
    check('reject-first-beyond-four', $fault // join(' ', map { $rejected{"X_Mark$_"} ? 'rejected' : 'accepted' } 1 .. 5),
          'accepted accepted accepted accepted rejected');
    check('reject-first-beyond-request', $fault // join(' ', map { $rejected{"X_Small$_"} ? 'rejected' : 'accepted' } 1 .. 3),
          'accepted accepted rejected');
    return;
}

sub judge_wrong {
    my ($name, $dir) = @_;
    my $spec = $WRONG{$name};
    my $stderr = -e "$dir/ioc.stderr" ? read_file("$dir/ioc.stderr") : '';
    my $stdout = -e "$dir/ioc.stdout" ? read_file("$dir/ioc.stdout") : '';
    my $status = -s "$dir/status" ? read_file("$dir/status") : 'none';
    $status =~ s/\s+\z//;
    my @module = grep { /^snmp3/ } split /\n/, $stderr;
    my @parts = ("status=$status",
                 (grep { $_ eq $spec->{reason} } @module) ? 'reason' : 'no reason line (' . (@module ? $module[0] : 'none') . ')',
                 (grep { $_ eq 'snmp3Ioc: startup script failed' } @module) ? 'failed-startup' : 'no failed-startup line',
                 -e "$dir/marker" ? 'marker' : 'no-marker',
                 "$stderr$stdout" =~ /iocRun: All initialization complete/ ? 'initialized' : 'not-initialized');
    check("wrong-$name", join(' ', @parts), 'status=1 reason failed-startup no-marker not-initialized');
    return;
}

# Appends a named instant to the marks of a directory.
sub command_mark {
    my ($dir, $name) = @_;
    open(my $fh, '>>', "$dir/marks.jsonl") or die "cannot append to $dir/marks.jsonl: $!\n";
    print {$fh} JSON::PP->new->canonical->encode({ name => $name, mono => clock_gettime(CLOCK_MONOTONIC) }), "\n"
        or die "write failed: $!\n";
    close($fh) or die "close failed: $!\n";
    return 0;
}

# Judges the named cases from their retained observations and writes results.json. A case whose directory is
# missing or whose driver did not finish makes the run incomplete.
sub command_judge {
    my ($output, @cases) = @_;
    my $incomplete = 0;
    for my $case (@cases) {
        my $dir = "$output/$case";
        if (!-e "$dir/complete") {
            print "INCOMPLETE $case\n";
            $incomplete = 1;
            next;
        }
        judge_period($dir) if $case eq 'period';
        judge_loss($dir) if $case eq 'loss';
        judge_engine($dir) if $case eq 'engine';
        judge_one_request($dir) if $case eq 'one-request';
        judge_each_reply($dir) if $case eq 'each-reply';
        judge_reply_time($dir) if $case eq 'reply-time';
        judge_reply_time_processing($dir) if $case eq 'reply-time-processing';
        judge_deadline_late($dir) if $case eq 'deadline-late';
        judge_deadline_silent($dir) if $case eq 'deadline-silent';
        judge_deadline_set($dir) if $case eq 'deadline-set';
        judge_silence_return($dir, 'silence-return', qw(A B C)) if $case eq 'silence-return';
        judge_silence_return($dir, 'first-return', qw(A B C F)) if $case eq 'first-return';
        judge_wrong_records($dir) if $case eq 'wrong-records';
        if ($case eq 'refused') {
            my $obs = observation($dir, 'refused');
            check('refused-admission', defined $obs ? join(' | ', map { field_of($obs, "F_$_.SEVR", "F_$_.STAT", "F_$_.AMSG") } 1, 2)
                  : missing($dir, 'refused'), join(' | ', ('INVALID READ request not admitted') x 2));
        }
        my %session = ('session-count' => ['C_In', 'READ'], 'session-bytes' => ['B_In', 'READ'],
                       'session-output' => ['W_Out', 'WRITE']);
        if (my $refused = $session{$case}) {
            my ($record, $status) = @$refused;
            my $obs = observation($dir, $case);
            check("refused-$case", defined $obs ? field_of($obs, "$record.SEVR", "$record.STAT", "$record.AMSG") : missing($dir, $case),
                  "INVALID $status request not admitted");
        }
        judge_wrong($1, $dir) if $case =~ /^wrong-(.+)$/ && $case ne 'wrong-records';
    }
    return 2 if $incomplete;
    my $passed = (!grep { !$_->{passed} } @checks) ? JSON::PP::true : JSON::PP::false;
    write_file("$output/results.json", encode({ scope => 'reply-driven', passed => $passed, checks => \@checks }));
    printf "%s: %s/results.json\n", $passed ? 'PASS' : 'FAIL', $output;
    return $passed ? 0 : 1;
}

sub main {
    my ($command, @args) = @_;
    my $usage = "usage: reply_driven.pl cases|port|prepare|observe|send|await|mark|offset|judge ARGUMENTS\n";
    defined $command or die $usage;
    return command_cases() if $command eq 'cases' && !@args;
    return command_port() if $command eq 'port' && !@args;
    return command_prepare(@args) if $command eq 'prepare' && @args >= 6;
    return command_observe(@args) if $command eq 'observe' && @args >= 2;
    return command_send(@args) if $command eq 'send' && @args >= 2;
    return command_await(@args) if $command eq 'await' && @args == 4;
    return command_mark(@args) if $command eq 'mark' && @args == 2;
    return command_offset(@args) if $command eq 'offset' && @args == 2;
    return command_judge(@args) if $command eq 'judge' && @args >= 2;
    die $usage;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "reply_driven.pl: $error";
    $status = 2;
};
exit $status;
