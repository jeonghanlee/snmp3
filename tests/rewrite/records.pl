#!/usr/bin/env perl
# Judge and helper of the record cell. test_records.bash keeps what the fixture agent and the record test program produced in the
# output directory (OUT); this script writes the configuration and judges. The cases baseline, shutdown, queued-shutdown, edges,
# accounting, near-deadline, deadline-queue, queued-simm, delayed-simm, retirement-flow, stop-inflight, stop-downstream, alarms, stop-enqueue-failed, policy, live-detach, stop-queued, rebuild, rebuild-maximum, rebuild-drained, rebuild-abandoned, wake-loop, repeat-detach and reply-time are moved so far.
#   records.pl port [FAMILY]         print a free UDP port of the loopback address of the family 4 (the default) or 6
#   records.pl sockets PID PORT OUT  write the sockets that the process holds as JSON to OUT
#   records.pl config OUT PORT CASE  write OUT/records.json for the agent on PORT and, for a case with fault proxies, for the
#                                    ports that OUT/NAME.port holds; for the case wake-loop also its database OUT/record-wake.db,
#                                    for the case reply-time also its sessions and subscriptions OUT/record-time.cmd
#   records.pl faultport FILE        print the port that the fault proxy announced in FILE (exit 1 when it announced none)
#   records.pl budgets OUT           print the budgets (ms) of the trials below and above the threshold that the three sampling
#                                    executions of the case deadline-queue measured
#   records.pl judge OUT CASE        judge a case, write OUT/results.json, print one line for each check and the verdict;
#                                    exit 0 (every check passed) or 1
# Exit status 2: the observations could not be read.
# The checks and their order are those of the former Python harness: the agent, the exit of the record test program, the four
# checks of the record path and the pressure phase, the checks that the case adds, the libraries of the program, the stop of the
# agent and the scan.
# Language level: Perl 5.26.
use strict;
use warnings;
use B ();
use Cwd qw(abs_path);
use File::Basename qw(dirname);
use IO::Socket::INET;
use IO::Socket::IP;
use JSON::PP;
use List::Util qw(max min);

my $ROOT = abs_path(dirname(__FILE__) . '/../..');
my @CASES = qw(baseline shutdown queued-shutdown edges accounting near-deadline deadline-queue queued-simm delayed-simm retirement-flow
               stop-inflight stop-downstream alarms stop-enqueue-failed policy live-detach stop-queued rebuild rebuild-maximum rebuild-drained rebuild-abandoned wake-loop repeat-detach reply-time);
my $AGENT = 'agent-ipv4-1';
# The second agent of a case (family 6) and the proxy after which it starts; the former harness starts it between the two proxies.
my $AGENT6 = 'agent-ipv6-2';
my %SECOND_AGENT = ('retirement-flow' => 'retirement-response');
# The fault proxies that a case starts after the agent, in the order of their start, and the windows of the Retired send that
# the case holds.
my %PROXIES = (accounting => [qw(active-response-delay active-response-drop)], 'near-deadline' => [qw(near-response-delay)],
               'deadline-queue' => [qw(queue-response-drop)], 'queued-simm' => [qw(active-response-delay active-response-drop)],
               'delayed-simm' => [qw(active-response-delay active-response-drop)],
               'retirement-flow' => [qw(retirement-response retirement-progress)], 'stop-inflight' => [qw(record-response-drop)],
               'stop-downstream' => [qw(record-response-drop)], 'alarms' => [qw(record-response-drop)],
               'stop-enqueue-failed' => [qw(record-response-drop)], 'policy' => [qw(record-response-drop)],
               'live-detach' => [qw(record-response-drop)], 'stop-queued' => [qw(queue-response-drop)],
               'rebuild' => [qw(queue-response-drop)], 'rebuild-maximum' => [qw(queue-response-drop)],
               'wake-loop' => [qw(record-response-drop)],
               'reply-time' => [qw(record-response-drop record-response-pass record-response-delay record-response-sub-delay
                                  record-response-sub-drop record-response-extra)],
               'repeat-detach' => [qw(record-response-drop)]);
# The cases whose second endpoint Dropped goes through the dropping fault proxy, with the prefix of the bindings that use it.
my %DROP_PREFIX = ('stop-inflight' => 'Timeout', 'stop-downstream' => 'Timeout', 'alarms' => 'Timeout',
                   'stop-enqueue-failed' => 'Timeout', 'policy' => 'Policy', 'live-detach' => 'Timeout',
                   'wake-loop' => 'Timeout', 'repeat-detach' => 'Timeout', 'reply-time' => 'Timeout');
my %WINDOWS = (accounting => 7, 'near-deadline' => 1, 'deadline-queue' => 1, 'queued-simm' => 1, 'retirement-flow' => 1);
# The cases that hold the Retired send and judge that the held batch has exactly this size (the others accept any size), and the
# case that judges that it holds more than one send.
my %BATCH = ('near-deadline' => 1, 'deadline-queue' => 1, 'queued-simm' => 1);
my %BATCH_OVER = ('retirement-flow' => 1);
# The cases that hold the Retired send of the normal executions only (the deadline executions hold none).
my %HOLD_NORMAL_ONLY = ('queued-simm' => 1, 'retirement-flow' => 1);
# The case near-deadline runs the program once for each margin (ms) and each repeat, the repeats being the outer loop.
my @NEAR_MARGINS = (14, 16, 18, 20, 22);
my $NEAR_REPEATS = 2;
my $NEAR_DELAY_MS = 300;
# The case deadline-queue runs the program for the samples of the relaunch, then below and above the interval that they measured.
my $DEADLINE_TRIALS = 3;
my $NATIVE_TIMEOUT_MS = 10000;
# The case rebuild-maximum: the fixture object of the maximum-capacity long string and its data bytes.
my $MAXIMUM_INDEX = 27;
my $MAXIMUM_BYTES = 32766;
# The case reply-time: the fixture object that is answered with genErr; the records of one set of record-time.db that send a
# request, by the way their outcome comes; and the number of records of its group.
my $ERROR_INDEX = 12;
my @TIME_INPUTS = qw(Ai Longin Int64in Stringin Lsi Waveform);
my @TIME_OUTPUTS = qw(Ao Longout Int64out Stringout Lso);
my $TIME_GROUP = 8;
# The native timeout of a request that a reply answers, in every case that keeps 100 ms for the profile Local; it is well
# above the longest pause seen at the proxy.
my $ANSWERED_TIMEOUT_MS = 2000;
# The case reply-time: the period of its two subscriptions, the longest one, and the records of the one behind the delaying proxy.
my $TIME_PERIOD_MS = 3600000;
my @TIME_SUBSCRIBED = qw(SubAi SubLongin SubInt64in SubStringin SubLsi SubWaveform);
# The case rebuild-drained: the delay from the observed exit of the runtime thread, after which the record drain starts, to the
# release of the Base callback queue (microseconds).
my $DRAINED_RELEASE_US = 1000000;
# The bound of the stop and the budget of the record drain that the cases stop-downstream and stop-enqueue-failed judge against (ms).
my $STOP_BOUND_MS = 2000;
my $DRAIN_BUDGET_MS = 2000;
# The alarm condition COMM (9) and the severity INVALID (3) of Base as the event live_detach encodes them: stat * 10 + sevr.
my $COMM_INVALID = 93;
# The case wake-loop: its records, and its bounds (passes and iterations for 10 s of idleness, times in microseconds).
my $WAKE_RECORDS = 200;
my $WAKE_REAP_BOUND_US = 20000;
# The calls of service() that the record of their order must hold.
my $ORDER_CALLS = 10;
my $WAKE_RESULT_BOUND_US = 40000;
my $WAKE_IDLE_PASSES = 130;
my $WAKE_WORKER_IDLE_ITERATIONS = 30;
my $WAKE_HANGUP_PASSES = 10;
my $WAKE_RESULT_FRAME_US = 2000;
# The cases that skip the checks of the baseline and pressure phases (the queue cases check their records trial by trial).
my %SKIP_SHARED = ('near-deadline' => 1, 'deadline-queue' => 1, 'queued-simm' => 1, 'delayed-simm' => 1, 'retirement-flow' => 1, 'stop-inflight' => 1, 'stop-downstream' => 1,
                    'stop-enqueue-failed' => 1, 'live-detach' => 1, 'stop-queued' => 1, 'rebuild' => 1, 'rebuild-maximum' => 1, 'rebuild-drained' => 1, 'rebuild-abandoned' => 1,
                    'wake-loop' => 1, 'reply-time' => 1,
                    'repeat-detach' => 1);
# The case repeat-detach: the two fields whose links it replaces, with the labels of their checks, the link type INST_IO, the status
# S_dev_badInpType and the runtime state Stopped that it judges against.
my @REPEAT_FIELDS = (['Records_TimeoutAi.INP', 'ai'], ['Records_TimeoutAo.OUT', 'ao']);
my $INST_IO = 12;
my $BAD_INP_TYPE = 33685511;
my $STOPPED = 4;
my $INCOMPLETE_STOPPED = 5;
# The case queued-simm runs the program for each mode and each output record kind; only the normal executions hold the Retired send.
my @SIMM_MODES = qw(normal deadline);
my @SIMM_KINDS = qw(Ao Longout Int64out Stringout Lso);
# The case retirement-flow runs the program for each mode and each input record kind; only the normal executions hold the Retired send.
my @RETIREMENT_MODES = qw(normal deadline);
my @RETIREMENT_KINDS = qw(Ai Longin Int64in Stringin Lsi Waveform);

# The bindings of the case: name, object index, operation, value type, capacity.
my @SPECS = (['IntegerRead', 1, 'get', 'integer', 1], ['Counter32Read', 2, 'get', 'counter32', 1],
             ['Counter64Read', 5, 'get', 'counter64', 1], ['OctetsRead', 6, 'get', 'octets', 1024],
             ['OidRead', 7, 'get', 'oid', 128], ['FloatRead', 9, 'get', 'opaqueFloat', 1],
             ['DoubleRead', 10, 'get', 'opaqueDouble', 1], ['IpRead', 8, 'get', 'ipAddress', 1],
             ['IntegerWrite', 1, 'set', 'integer', 1], ['Counter64Write', 5, 'set', 'counter64', 1],
             ['OctetsWrite', 6, 'set', 'octets', 1024], ['MaxOctetsRead', 6, 'get', 'octets', 32766],
             ['MaxOctetsWrite', 6, 'set', 'octets', 32766], ['FloatWrite', 9, 'set', 'opaqueFloat', 1]);

# Of the lines of loop_order.gdb: the number of calls of service() by the servicing thread, the thread of the first
# call, and the number of them that the next recorded call of that thread follows without a wait. A hit of the PLT
# entry is not a call.
sub service_order {
    my ($path) = @_;
    return (0, 0) unless -r $path;
    my ($loop, @events);
    for my $line (split /\n/, read_file($path)) {
        my ($name, $thread, $symbol) = $line =~ /^EVENT (service|wait) (\d+)\s?(.*)/ or next;
        next if $name eq 'service' && $symbol =~ /\@plt/;
        $loop //= $thread if $name eq 'service';
        push @events, $name if defined $loop && $thread == $loop;
    }
    my $again = grep { $events[ $_ - 1 ] eq 'service' && $events[$_] eq 'service' } 1 .. $#events;
    return ($again, scalar grep { $_ eq 'service' } @events);
}

sub read_file {
    my ($path) = @_;
    open(my $fh, '<:raw', $path) or die "cannot read $path: $!\n";
    local $/;
    my $text = <$fh>;
    close($fh);
    return defined $text ? $text : '';
}

sub write_file {
    my ($path, $text) = @_;
    open(my $fh, '>:raw', $path) or die "cannot write $path: $!\n";
    print {$fh} $text or die "cannot write $path: $!\n";
    close($fh) or die "cannot close $path: $!\n";
    return;
}

sub is_true {
    my ($value) = @_;
    return defined $value && ref $value eq 'JSON::PP::Boolean' && $value ? 1 : 0;
}

sub is_false {
    my ($value) = @_;
    return defined $value && ref $value eq 'JSON::PP::Boolean' && !$value ? 1 : 0;
}

sub is_number {
    my ($value) = @_;
    return defined $value && !ref $value && $value =~ /^-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?\z/ ? 1 : 0;
}

# A JSON integer as JSON::PP decodes it: an integer scalar that has never held a string or a floating point value. A JSON string
# keeps its string flag and a JSON fraction its floating point flag even after a numeric comparison, so neither passes.
sub is_integer {
    my ($value) = @_;
    return 0 if !defined $value || ref $value;
    my $flags = B::svref_2object(\$value)->FLAGS;
    return ($flags & B::SVf_IOK()) && !($flags & (B::SVf_NOK() | B::SVf_POK())) ? 1 : 0;
}

# A JSON string as JSON::PP decodes it: a string scalar without a number flag.
sub is_text {
    my ($value) = @_;
    return 0 if !defined $value || ref $value;
    my $flags = B::svref_2object(\$value)->FLAGS;
    return ($flags & B::SVf_POK()) && !($flags & (B::SVf_IOK() | B::SVf_NOK())) ? 1 : 0;
}

# The value of a key that the event must hold; a missing key ends the judgment as the former harness did (KeyError).
sub required {
    my ($event, $key) = @_;
    exists $event->{$key} or die "event without $key\n";
    return $event->{$key};
}

sub free_port {
    my ($family) = @_;
    $family //= 4;
    $family =~ /^[46]\z/ or die "usage: records.pl port [4|6]\n";
    my $socket = $family == 4 ? IO::Socket::INET->new(Proto => 'udp', LocalAddr => '127.0.0.1', LocalPort => 0)
                              : IO::Socket::IP->new(Proto => 'udp', Domain => AF_INET6, LocalAddr => '::1', LocalPort => 0)
        or die "cannot bind a UDP socket: $!\n";
    print $socket->sockport(), "\n";
    close($socket);
    return 0;
}

sub sockets {
    my ($pid, $port, $path) = @_;
    defined $path && $pid =~ /^\d+$/ or die "usage: records.pl sockets PID PORT OUT\n";
    my %inodes;
    opendir(my $dh, "/proc/$pid/fd") or die "cannot read the descriptors of $pid: $!\n";
    for my $name (readdir $dh) {
        my $target = readlink("/proc/$pid/fd/$name");
        $inodes{$1} = 1 if defined $target && $target =~ /^socket:\[(\d+)\]\z/;
    }
    closedir($dh);
    my @listeners;
    for my $table (qw(udp udp6 tcp tcp6)) {
        open(my $fh, '<', "/proc/$pid/net/$table") or next;
        my $header = <$fh>;
        while (my $line = <$fh>) {
            my @fields = split ' ', $line;
            next unless @fields > 9 && $inodes{ $fields[9] };
            push @listeners, { table => $table, local => $fields[1], state => $fields[3], inode => $fields[9] };
        }
        close($fh);
    }
    write_file($path, JSON::PP->new->canonical->pretty->encode({ pid => $pid + 0, sockets => \@listeners }));
    return 0;
}

sub config {
    my ($dir, $port, $case) = @_;
    defined $port && $port =~ /^\d+$/ or die "usage: records.pl config OUT PORT CASE\n";
    $case //= 'baseline';
    my @bindings;
    for my $spec (@SPECS) {
        my ($name, $index, $operation, $type, $capacity) = @$spec;
        push @bindings, { id => $name, endpoint => 'Local', oid => "1.3.6.1.4.1.53864.4.$index.0", operation => $operation,
                          valueType => $type, capacity => $capacity + 0 };
    }
    my %local = (id => 'Local', version => '2c', communityFile => "$dir/$AGENT-community", timeoutMs => 100, retries => 0,
                 maxVarbinds => 16);
    my @profiles = (\%local);
    my @endpoints = ({ id => 'Local', address => '127.0.0.1', port => $port + 0, profile => 'Local' });
    my ($dropped_port, @outputs);
    if ($case eq 'accounting' || $case eq 'queued-simm' || $case eq 'delayed-simm') {
        my ($delayed, $dropped) = map { (split ' ', read_file("$dir/$_.port"))[0] + 0 } @{ $PROXIES{$case} };
        push @profiles, { %local, id => 'Delayed', timeoutMs => 1500 }, { %local, id => 'NativeRetry', retries => 1 };
        push @endpoints, { id => 'Delayed', address => '127.0.0.1', port => $delayed, profile => 'Delayed' },
                         { id => 'Dropped', address => '127.0.0.1', port => $dropped, profile => 'Local' },
                         { id => 'NativeRetry', address => '127.0.0.1', port => $dropped, profile => 'NativeRetry' };
        $dropped_port = $dropped;
        @outputs = grep { $_->{operation} eq 'set' } @bindings;
        my ($float) = grep { $_->{id} eq 'FloatWrite' } @outputs;
        push @bindings, (map { { %$_, id => "Active$_->{id}", endpoint => 'Delayed' } } @outputs),
                        { %$float, id => 'RetryFloatWrite', endpoint => 'Dropped' },
                        { %$float, id => 'NativeRetryFloatWrite', endpoint => 'NativeRetry' };
    }
    if ($case eq 'queued-simm') {
        push @profiles, { %local, id => 'Deadline', timeoutMs => $NATIVE_TIMEOUT_MS };
        push @endpoints, { id => 'Deadline', address => '127.0.0.1', port => $dropped_port, profile => 'Deadline' };
        push @bindings, map { { %$_, id => "Deadline$_->{id}", endpoint => 'Deadline' } } @outputs;
    }
    if ($case eq 'retirement-flow') {
        # The Local endpoint goes through the controlled proxy; the independent address is the second agent (family 6) behind its
        # own proxy, and reads through it while the Local source is held.
        my ($response, $progress) = map { (split ' ', read_file("$dir/$_.port"))[0] + 0 } @{ $PROXIES{$case} };
        $endpoints[0]{port} = $response;
        $local{timeoutMs} = $NATIVE_TIMEOUT_MS;
        push @profiles, { %local, id => 'Local6', communityFile => "$dir/$AGENT6-community" };
        push @endpoints, { id => 'Direct6', address => '::1', port => $progress, profile => 'Local6' };
        my ($read) = grep { $_->{id} eq 'IntegerRead' } @bindings;
        push @bindings, { %$read, id => 'ProgressRead', endpoint => 'Direct6' };
    }
    if (defined $DROP_PREFIX{$case}) {
        # The Dropped endpoint is the fault proxy in front of the agent; every binding is repeated on it under the prefix.
        my ($dropped) = map { (split ' ', read_file("$dir/$_.port"))[0] + 0 } @{ $PROXIES{$case} };
        push @endpoints, { id => 'Dropped', address => '127.0.0.1', port => $dropped, profile => 'Local' };
        push @bindings, map { { %$_, id => "$DROP_PREFIX{$case}$_->{id}", endpoint => 'Dropped' } } @bindings;
    }
    if ($case eq 'reply-time') {
        # The Local endpoint goes through the passing proxy, which logs the time of each reply. An object that the agent answers
        # with genErr, and every other read object again in one group.
        my ($dropped, $passing, $delayed, $live, $dead, $extra) = map { (split ' ', read_file("$dir/$_.port"))[0] + 0 } @{ $PROXIES{$case} };
        $endpoints[0]{port} = $passing;
        # The requests that no reply ends go to the dropping and to the delaying proxy, with a profile that waits longer than
        # every deadline of the case.
        push @profiles, { %local, id => 'Held', timeoutMs => $NATIVE_TIMEOUT_MS };
        push @endpoints, { id => 'Held', address => '127.0.0.1', port => $dropped, profile => 'Held' },
                         { id => 'Late', address => '127.0.0.1', port => $delayed, profile => 'Held' };
        my ($integer) = grep { $_->{id} eq 'IntegerRead' } @bindings;
        # A user that the agent does not know, which it answers with a security report, and a proxy that adds a variable to
        # the first response, which the worker rejects.
        push @profiles, { id => 'Report', version => '3', user => 'absentFixtureUser', securityLevel => 'noAuthNoPriv',
                          timeoutMs => $NATIVE_TIMEOUT_MS, retries => 0, maxVarbinds => 16 };
        push @endpoints, { id => 'Report', address => '127.0.0.1', port => $port + 0, profile => 'Report' },
                         { id => 'Rejected', address => '127.0.0.1', port => $extra, profile => 'Held' };
        push @bindings, map { { %$integer, id => "${_}IntegerRead", endpoint => $_ } } qw(Held Late Report Rejected);
        # One subscription behind a proxy of its own that delays each response, and one behind a dropping proxy of its own;
        # their period is one hour, so each sends one round.
        my $session = "version=2c communityFile=$dir/$AGENT-community retries=0";
        write_file("$dir/record-time.cmd",
            "snmp3Session TimeLive 127.0.0.1:$live $session timeoutMs=5000\n"
          . "snmp3Session TimeDead 127.0.0.1:$dead $session timeoutMs=1500\n"
          . "snmp3Subscription SubLive TimeLive $TIME_PERIOD_MS\n"
          . "snmp3Subscription SubDead TimeDead $TIME_PERIOD_MS\n");
        push @bindings, { id => 'ErrorRead', endpoint => 'Local', oid => "1.3.6.1.4.1.53864.4.$ERROR_INDEX.0", operation => 'get',
                          valueType => 'integer', capacity => 1 },
            map { { %$_, id => "Group$_->{id}", group => 'OneReply' } }
            grep { $_->{endpoint} eq 'Local' && $_->{operation} eq 'get' && $_->{id} ne 'MaxOctetsRead' } @bindings;
    }
    if ($case eq 'near-deadline') {
        my ($delayed) = map { (split ' ', read_file("$dir/$_.port"))[0] + 0 } @{ $PROXIES{$case} };
        push @profiles, { %local, id => 'Near', timeoutMs => 5 * $NEAR_DELAY_MS };
        push @endpoints, { id => 'NearDelayed', address => '127.0.0.1', port => $delayed, profile => 'Near' };
        push @bindings, { id => 'NearFloatWrite', endpoint => 'NearDelayed', oid => '1.3.6.1.4.1.53864.4.9.0', operation => 'set',
                          valueType => 'opaqueFloat', capacity => 1 };
    }
    if ($case eq 'deadline-queue' || $case eq 'stop-queued' || $case eq 'rebuild') {
        my ($dropped) = map { (split ' ', read_file("$dir/$_.port"))[0] + 0 } @{ $PROXIES{$case} };
        push @profiles, { %local, id => 'Slow', timeoutMs => $NATIVE_TIMEOUT_MS };
        push @endpoints, { id => 'QueueDropped', address => '127.0.0.1', port => $dropped, profile => 'Slow' };
        push @bindings, { id => 'QueueFloatWrite', endpoint => 'QueueDropped', oid => '1.3.6.1.4.1.53864.4.9.0', operation => 'set',
                          valueType => 'opaqueFloat', capacity => 1 };
    }
    if ($case eq 'rebuild-maximum') {
        # The maximum-capacity long string object: a SET and a GET through the dropping proxy for the stop, and a SET and a GET
        # on the agent for the second activation.
        my ($dropped) = map { (split ' ', read_file("$dir/$_.port"))[0] + 0 } @{ $PROXIES{$case} };
        my $oid = "1.3.6.1.4.1.53864.4.$MAXIMUM_INDEX.0";
        push @profiles, { %local, id => 'Slow', timeoutMs => $NATIVE_TIMEOUT_MS };
        push @endpoints, { id => 'QueueDropped', address => '127.0.0.1', port => $dropped, profile => 'Slow' };
        push @bindings, map { { id => $_->[0], endpoint => $_->[1], oid => $oid, operation => $_->[2], valueType => 'octets',
                                capacity => $MAXIMUM_BYTES } }
            (['QueueOctetsWrite', 'QueueDropped', 'set'], ['QueueOctetsRead', 'QueueDropped', 'get'],
             ['MaximumWrite', 'Local', 'set'], ['MaximumRead', 'Local', 'get']);
    }
    if ($case eq 'wake-loop') {
        # Records whose requests the Dropped endpoint never answers, one lock set for each, and one record on the answering agent.
        my $rows = join('', map { sprintf("record(longin, \"\$(P)W%03d\") {\n    field(DTYP, \"snmp3\")\n" .
            "    field(INP, \"\@binding=TimeoutIntegerRead deadline_ms=30000\")\n    field(MDEL, \"-1\")\n}\n", $_) } 0 .. $WAKE_RECORDS - 1);
        $rows .= "record(longin, \"\$(P)WakeResult\") {\n    field(DTYP, \"snmp3\")\n" .
            "    field(INP, \"\@binding=IntegerRead deadline_ms=5000\")\n    field(MDEL, \"-1\")\n}\n";
        write_file("$dir/record-wake.db", $rows);
    }
    if ($local{timeoutMs} == 100) {
        # A request that a reply answers waits long for it, so that a pause of the proxy or of the host does not end it; the
        # records that get no reply on a dropping endpoint keep the short timeout of the profile Local. A case that sets its
        # own timeout for the profile Local keeps it.
        push @profiles, { %local, id => 'Answered', timeoutMs => $ANSWERED_TIMEOUT_MS };
        $endpoints[0]{profile} = 'Answered';
    }
    write_file("$dir/records.json", JSON::PP->new->canonical->pretty->encode({ schema => 1, profiles => \@profiles,
        endpoints => \@endpoints, bindings => \@bindings }));
    return 0;
}

# The port that a fault proxy announced in its first fault_ready event.
sub fault_port {
    my ($path) = @_;
    defined $path or die "usage: records.pl faultport FILE\n";
    -f $path or return 1;
    for my $line (split /\n/, read_file($path)) {
        next unless substr($line, 0, 1) eq '{';
        my $event = eval { JSON::PP->new->utf8->decode($line) };
        next unless ref $event eq 'HASH' && ($event->{event} // '') eq 'fault_ready' && $event->{port};
        print "$event->{port}\n";
        return 0;
    }
    return 1;
}

# The libraries that the loader initialized, as real paths (LD_DEBUG=libs prints "calling init:").
sub libraries {
    my ($path) = @_;
    return () unless -f $path;
    my %found;
    for my $line (split /\n/, read_file($path)) {
        next unless $line =~ /calling init:\s*(\S+)/;
        my $real = abs_path($1);
        $found{$real} = 1 if defined $real && -f $real;
    }
    return sort keys %found;
}

sub digests {
    my (@paths) = @_;
    my @existing = grep { -f $_ } @paths;
    return {} unless @existing;
    open(my $fh, '-|', 'sha256sum', '--', @existing) or die "cannot run sha256sum: $!\n";
    my %found;
    while (my $line = <$fh>) {
        $found{$2} = $1 if $line =~ /^([0-9a-f]{64})\s+(\S.*)$/;
    }
    close($fh);
    return \%found;
}

# The JSON objects of the record test program: each line that begins with { is one event. A line that is no JSON object ends the
# judgment, unless the name of a replacement event is given: the line is then that event.
sub events {
    my ($text, $replacement) = @_;
    my @found;
    for my $line (split /\n/, $text) {
        next unless substr($line, 0, 1) eq '{';
        my $event = eval { JSON::PP->new->utf8->decode($line) };
        my $error = $@;
        if (ref $event ne 'HASH') {
            defined $replacement or die defined $event ? "record event must be an object\n" : $error;
            $event = { event => $replacement };
        }
        push @found, $event;
    }
    return @found;
}

# True when at least one event of the kind has every named field true.
sub any_event {
    my ($observed, $kind, @fields) = @_;
    for my $event (@$observed) {
        next unless ($event->{event} // '') eq $kind;
        return 1 unless grep { !$event->{$_} } @fields;
    }
    return 0;
}

# How many events of the kind have the field true.
sub count_events {
    my ($observed, $kind, $field) = @_;
    return scalar(grep { ($_->{event} // '') eq $kind && $_->{$field} } @$observed);
}

# The names of the executions of the program in the order of their start, each the prefix of its files in OUT.
sub run_tags {
    my ($case) = @_;
    if ($case eq 'deadline-queue') {
        return ((map { "records-sample-$_" } 1 .. $DEADLINE_TRIALS), 'records-below', 'records-above');
    }
    if ($case eq 'queued-simm') {
        return map { my $mode = $_; map { "records-$mode-$_" } @SIMM_KINDS } @SIMM_MODES;
    }
    if ($case eq 'retirement-flow') {
        return map { my $mode = $_; map { "records-$mode-$_" } @RETIREMENT_KINDS } @RETIREMENT_MODES;
    }
    return qw(records-stop records-shutdown) if $case eq 'stop-downstream';
    return qw(records-within records-late records-after) if $case eq 'stop-enqueue-failed';
    return qw(records-live records-drain) if $case eq 'live-detach';
    return 'records' unless $case eq 'near-deadline';
    return map { my $repeat = $_; map { "records-near-${_}ms-$repeat" } @NEAR_MARGINS } 1 .. $NEAR_REPEATS;
}

# The interval of a deadline trial from the admission of the second generation, or from the deadline when the admission was not
# measured (0 when neither was).
sub relaunch_interval {
    my ($event) = @_;
    return required($event, 'admission_to_ready_us') || required($event, 'deadline_to_ready_us');
}

# The intervals of the deadline trials among the events that were measured (a trial without an interval leaves none).
sub measured_intervals {
    my (@events) = @_;
    return grep { $_ } map { relaunch_interval($_) } grep { ($_->{event} // '') eq 'deadline_queue' } @events;
}

# The budgets (ms) of the trial below and of the trial above the interval that the sampling executions measured: half of the
# smallest and twice the largest, and at least 1.
sub deadline_budgets {
    my ($dir) = @_;
    my @samples = measured_intervals(map { events(read_file("$dir/records-sample-$_.stdout")) } 1 .. $DEADLINE_TRIALS);
    my ($low, $high) = @samples ? (min(@samples), max(@samples)) : (0, 0);
    return (max(1, int($low / 2000)), max(1, int($high * 2 / 1000)));
}

sub budgets {
    my ($dir) = @_;
    defined $dir && -d $dir or die "usage: records.pl budgets OUT\n";
    printf "%d %d\n", deadline_budgets($dir);
    return 0;
}

# How many SET requests (command 163) the fault proxy traced between the two line counts that the driver took around the
# execution TAG.
sub proxy_sets {
    my ($dir, $tag, $name) = @_;
    -f "$dir/$tag.proxy-lines" or die "the lines of the fault proxy around $tag were not kept\n";
    my ($before, $after) = split ' ', read_file("$dir/$tag.proxy-lines");
    my @lines = split /\n/, read_file("$dir/$name.stdout");
    my $count = 0;
    for my $index ($before .. $after - 1) {
        my $line = $lines[$index];
        next unless defined $line && substr($line, 0, 1) eq '{';
        my $event = eval { JSON::PP->new->utf8->decode($line) };
        next unless ref $event eq 'HASH' && ($event->{event} // '') eq 'fault_request' && ($event->{command} // -1) == 163;
        $count++;
    }
    return $count;
}

# The three counters of each "snmp3 queue:" report line of an execution, each as the text of the numbers joined by commas.
sub queue_counter_lines {
    my ($path) = @_;
    my @found;
    for my $line (split /\n/, read_file($path)) {
        push @found, join(',', $1 + 0, $2 + 0, $3 + 0)
            if $line =~ /^snmp3 queue: .* behindRetirement=(\d+) behindAdmitted=(\d+) behindNeverSent=(\d+)$/;
    }
    return @found;
}

# The three counters of the first "snmp3 queue:" report line of an execution (the empty list when it printed none).
sub queue_counters {
    my ($path) = @_;
    my ($first) = queue_counter_lines($path);
    return defined $first ? split(/,/, $first) : ();
}

# What the case deadline-queue adds to the events of one execution: the SET requests that the proxy traced during it and, for
# the trials below and above, the budget that the driver gave it.
sub annotate_deadline {
    my ($run, $dir, $tag) = @_;
    my $sets = proxy_sets($dir, $tag, $PROXIES{'deadline-queue'}[0]);
    my $budget = $tag eq 'records-below' ? (deadline_budgets($dir))[0] : $tag eq 'records-above' ? (deadline_budgets($dir))[1] : undef;
    for my $event (grep { ($_->{event} // '') eq 'deadline_queue' } @$run) {
        $event->{proxy_sets} = $sets;
        $event->{budget_ms} = $budget if defined $budget;
    }
    return;
}

# After the last sampling execution: the check of the samples and the event with their threshold.
sub deadline_threshold {
    my ($checks, $observed) = @_;
    my @samples = measured_intervals(@$observed);
    push @$checks, ['deadline-threshold-sampled', @samples == $DEADLINE_TRIALS ? 1 : 0];
    my ($low, $high) = @samples ? (min(@samples), max(@samples)) : (0, 0);
    push @$observed, { event => 'deadline_threshold', trials => $DEADLINE_TRIALS, samples_us => \@samples,
                       minimum_us => $low, maximum_us => $high };
    return;
}

# After the last execution: the event with every relaunch that the case measured, sampling and budget trials alike.
sub deadline_all_relaunches {
    my ($observed) = @_;
    my ($threshold) = grep { ($_->{event} // '') eq 'deadline_threshold' } @$observed;
    my @relaunches = (@{ $threshold->{samples_us} || [] },
        measured_intervals(grep { ($_->{trial} // '') =~ /^(?:below|above)\z/ } @$observed));
    push @$observed, { event => 'deadline_threshold_all', trials => scalar(@relaunches), samples_us => \@relaunches,
                       minimum_us => @relaunches ? min(@relaunches) : 0, maximum_us => @relaunches ? max(@relaunches) : 0 };
    return;
}

# True when the receipt of the hold shows a hold that ran to its end with the windows of the case. Without a receipt the hold did
# not run to its end, and the check fails instead of being left out.
sub hold_ok {
    my ($dir, $tag, $case) = @_;
    my $held = -f "$dir/$tag.retired.json" ? decode_json(read_file("$dir/$tag.retired.json")) : {};
    return (!grep { !$held->{$_} } qw(attached held released detached)) && !$held->{error} && !$held->{cleanup_error} &&
           ($held->{activation} // -1) == 1 && @{ $held->{windows_held} || [] } == $WINDOWS{$case} &&
           (!defined $BATCH{$case} || ($held->{batch} // 0) == $BATCH{$case}) &&
           (!defined $BATCH_OVER{$case} || ($held->{batch} // 0) > $BATCH_OVER{$case}) ? 1 : 0;
}

# The checks of the case repeat-detach. Every property is judged even when another event is missing or malformed; a value that must
# be an integer passes only as a JSON integer and a link only as a JSON string or null.
sub repeat_detach_checks {
    my ($checks, $observed) = @_;
    my %fields = map { ($_->[0] => 1) } @REPEAT_FIELDS;
    my $named = sub {
        my ($value, $name) = @_;
        return defined $value && !ref $value && $value eq $name ? 1 : 0;
    };
    # The one event of the kind, or an empty event when there is none or more than one.
    my $one = sub {
        my ($name) = @_;
        my @matches = grep { $named->($_->{event}, $name) } @$observed;
        return @matches == 1 ? $matches[0] : {};
    };
    my $known_field = sub {
        my ($value) = @_;
        return defined $value && !ref $value && $fields{$value} ? 1 : 0;
    };
    # The two rows of an event by field, or an empty map unless it holds exactly one row of each field.
    my $records = sub {
        my ($event) = @_;
        my $rows = $event->{records};
        return {} unless ref $rows eq 'ARRAY' && @$rows == @REPEAT_FIELDS;
        return {} if grep { ref $_ ne 'HASH' || !$known_field->($_->{field}) } @$rows;
        my %found = map { ($_->{field} => $_) } @$rows;
        return keys(%found) == @REPEAT_FIELDS ? \%found : {};
    };
    my $snapshot = sub {
        my ($row) = @_;
        return 0 unless ref $row eq 'HASH' && $known_field->($row->{field});
        return 0 if grep { !is_integer($row->{$_}) } qw(record link_type dset dpvt contexts);
        return 0 unless exists $row->{link} && (!defined $row->{link} || is_text($row->{link}));
        return exists $row->{context_record} && (!defined $row->{context_record} || is_integer($row->{context_record})) ? 1 : 0;
    };
    my $baseline = $one->('repeat_detach_baseline');
    my $originals = $records->($baseline);
    my $initial = $records->($one->('repeat_detach'));
    my $retained = $baseline->{contexts};
    my $ready = is_true($baseline->{ready}) && is_integer($retained) && $retained > 0 && keys(%$originals) == 2 ? 1 : 0;
    for my $row ($ready ? values %$originals : ()) {
        $ready = 0 unless $snapshot->($row) && $row->{record} > 0 && $row->{dset} > 0 && $row->{dpvt} > 0 &&
            defined $row->{context_record} && $row->{context_record} == $row->{record} && $row->{link_type} == $INST_IO &&
            is_text($row->{link}) && length($row->{link}) && $row->{contexts} == $retained;
    }
    my @attempts = grep { $named->($_->{event}, 'repeat_detach_attempt') } @$observed;
    my @sequence = grep { index($_, 'repeat_detach') == 0 } map { defined $_->{event} ? "$_->{event}" : '' } @$observed;
    my @expected_sequence = ('repeat_detach_baseline', 'repeat_detach', ('repeat_detach_attempt') x 4, 'repeat_detach_before_free',
        'repeat_detach_cleanup');
    push @$checks, ['repeat-detach-events', @sequence == @expected_sequence &&
        !(grep { $sequence[$_] ne $expected_sequence[$_] } 0 .. $#expected_sequence) ? 1 : 0];
    push @$checks, ['repeat-detach-fixture-ready', $ready];
    # The four attempts in the order ai 1, ao 1, ai 2, ao 2, each with a replacement link other than the original one.
    my @expected = map { my $number = $_; map { [$_->[0], $number] } @REPEAT_FIELDS } 1, 2;
    my $four = @attempts == 4 ? 1 : 0;
    for my $index ($four ? 0 .. $#expected : ()) {
        my ($event, $field, $number) = ($attempts[$index], @{ $expected[$index] });
        my $replacement = $event->{replacement};
        my $link = ($originals->{$field} || {})->{link};
        $four = 0 unless $named->($event->{field}, $field) && is_integer($event->{attempt}) && $event->{attempt} == $number &&
            is_true($event->{attempted}) && is_text($replacement) && index($replacement, '@binding=') == 0 &&
            (!defined $link || substr($replacement, 1) ne $link);
    }
    push @$checks, ['repeat-detach-four-attempts', $four];
    # The six properties of a snapshot against the row of the baseline.
    my $check_snapshot = sub {
        my ($prefix, $row, $original) = @_;
        my $valid = $ready && $snapshot->($row) && $snapshot->($original) && $row->{record} == $original->{record} ? 1 : 0;
        my $same_link = $valid && (defined $row->{link} ? defined $original->{link} && $row->{link} eq $original->{link} :
            !defined $original->{link});
        push @$checks, ["$prefix-link-type", $valid && $row->{link_type} == $original->{link_type} ? 1 : 0];
        push @$checks, ["$prefix-link", $same_link ? 1 : 0];
        push @$checks, ["$prefix-dset", $valid && $row->{dset} == $original->{dset} ? 1 : 0];
        push @$checks, ["$prefix-dpvt-null", $valid && $row->{dpvt} == 0 ? 1 : 0];
        push @$checks, ["$prefix-context-record-null", $valid && defined $row->{context_record} && $row->{context_record} == 0 ? 1 : 0];
        push @$checks, ["$prefix-contexts-retained", $valid && $row->{contexts} == $retained ? 1 : 0];
    };
    for my $pair (@REPEAT_FIELDS) {
        my ($field, $label) = @$pair;
        my $original = $originals->{$field} || {};
        $check_snapshot->("repeat-detach-first-$label", $initial->{$field} || {}, $original);
        for my $number (1, 2) {
            my @matches = grep { $named->($_->{field}, $field) && is_integer($_->{attempt}) && $_->{attempt} == $number } @attempts;
            my $attempt = @matches == 1 ? $matches[0] : {};
            my $prefix = "repeat-detach-$label-$number";
            push @$checks, ["$prefix-refused", is_true($attempt->{attempted}) && is_integer($attempt->{status}) &&
                $attempt->{status} == $BAD_INP_TYPE ? 1 : 0];
            my $row = $attempt->{snapshot};
            $check_snapshot->($prefix, ref $row eq 'HASH' ? $row : {}, $original);
        }
    }
    my $before_free = $one->('repeat_detach_before_free');
    push @$checks, ['repeat-detach-contexts-retained-before-free', $ready && is_integer($before_free->{contexts}) &&
        $before_free->{contexts} == $retained ? 1 : 0];
    my $cleanup = $one->('repeat_detach_cleanup');
    push @$checks, ['repeat-detach-cleanup-contexts-zero', is_integer($cleanup->{contexts}) && $cleanup->{contexts} == 0 ? 1 : 0];
    push @$checks, ['repeat-detach-cleanup-stopped', is_integer($cleanup->{state}) && $cleanup->{state} == $STOPPED ? 1 : 0];
    return;
}

# The checks that the former harness adds for a case after the checks that every case shares.
sub case_checks {
    my ($checks, $case, $observed, $dir) = @_;
    if ($case eq 'shutdown') {
        push @$checks, ['actual-blocked-shutdown', any_event($observed, 'blocked_shutdown', qw(waited_for_entered restart_rejected))];
    } elsif ($case eq 'queued-shutdown') {
        push @$checks, ['actual-queued-shutdown', any_event($observed, 'queued_shutdown',
            qw(storage_retained_until_cleanup abandoned_finalized_once restart_rejected))];
    } elsif ($case eq 'accounting') {
        my @windows = grep { ($_->{event} // '') eq 'accounting_window' } @$observed;
        my @seen = grep { required($_, 'observed') } @windows;
        my $window_ok = 1;
        for my $event (@seen) {
            next if required($event, 'peak_count') == 2 && required($event, 'peak_bytes') == 2 * required($event, 'single_bytes') &&
                required($event, 'retirement_pending') == 1 && required($event, 'queued') == 1;
            $window_ok = 0;
            last;
        }
        push @$checks, ['two-generation-window-observed', @seen && $window_ok];
        my $latest = @windows == 3 ? 1 : 0;
        for my $event ($latest ? @windows : ()) {
            next if required($event, 'generations') == 2 && required($event, 'sevr') eq 'NO_ALARM';
            $latest = 0;
            last;
        }
        push @$checks, ['two-generation-trials-latest-sent', $latest];
        my ($limit) = grep { ($_->{event} // '') eq 'accounting_limit' } @$observed;
        $limit ||= {};
        push @$checks, ['count-limit-rejects-reprocess-synchronously', ($limit->{limited_generations} // -1) == 1 &&
            ($limit->{limited_stat} // '') eq 'WRITE' && ($limit->{limited_sevr} // '') eq 'INVALID' && ($limit->{limited_pact} // -1) == 0];
        push @$checks, ['raised-limit-admits-explicit-request', ($limit->{explicit_sevr} // '') eq 'NO_ALARM' &&
            ($limit->{explicit_completions} // -1) == 1];
        push @$observed, { event => 'accounting_summary', trials => scalar(@windows), window_observed => scalar(@seen) };
    } elsif ($case eq 'near-deadline') {
        my @trials = grep { ($_->{event} // '') eq 'near_deadline' } @$observed;
        push @$checks, ['near-deadline-trials-completed', @trials == @NEAR_MARGINS * $NEAR_REPEATS ? 1 : 0];
        my $contained = scalar(grep { required($_, 'contained_after_result') } @trials);
        my $exercised = scalar(grep { required($_, 'grace_exercised') } @trials);
        push @$observed, { event => 'near_deadline_summary', trials => scalar(@trials), contained_after_result => $contained,
                           status => $contained ? 'observed' : 'not observed', grace_exercised => $exercised,
                           grace_status => $exercised ? 'run' : 'not run' };
        # The Retired send is held past the budget, so every trial whose result was judged before the budget exercises the
        # grace and none is contained after its success.
        my @before = grep { required($_, 'decision_us') && required($_, 'decision_us') < required($_, 'deadline_us') } @trials;
        my $early = @before ? 1 : 0;
        for my $event ($early ? @before : ()) {
            next if required($event, 'grace_exercised') && !required($event, 'contained_after_result');
            $early = 0;
            last;
        }
        push @$checks, ['near-deadline-grace-exercised-in-every-early-trial', $early];
    } elsif ($case eq 'deadline-queue') {
        my (%trials, @order);
        for my $event (grep { ($_->{event} // '') eq 'deadline_queue' } @$observed) {
            my $trial = required($event, 'trial');
            push @order, $trial unless exists $trials{$trial};
            $trials{$trial} = $event;
        }
        my @summaries = grep { ($_->{event} // '') eq 'record_summary' } @$observed;
        push @$checks, ['deadline-trials-completed', @summaries == $DEADLINE_TRIALS + 2 ? 1 : 0];
        my $below = $trials{below} || {};
        my $above = $trials{above} || {};
        # The proxy sees the first SET and the follow-up SET; the queued second generation is never sent.
        push @$checks, ['below-threshold-queued-generation-not-sent', ($below->{generation} // -1) == 2 &&
            !$below->{second_dispatched} && ($below->{proxy_sets} // -1) == 2 && ($below->{stat} // '') eq 'COMM' &&
            ($below->{sevr} // '') eq 'INVALID'];
        push @$checks, ['below-threshold-never-sent-message', ($below->{amsg} // '') eq 'deadline before send'];
        # (behindRetirement, behindAdmitted, behindNeverSent): the queued generation was admitted behind its predecessor in both
        # trials and expired unsent only below the threshold.
        push @$checks, ['queue-report-counters', join(',', queue_counters("$dir/records-below.stdout")) eq '0,1,1' &&
            join(',', queue_counters("$dir/records-above.stdout")) eq '0,1,0'];
        my ($all) = grep { ($_->{event} // '') eq 'deadline_threshold_all' } @$observed;
        $all ||= {};
        my @listed = @{ $all->{samples_us} || [] };
        my @measured = map { relaunch_interval($_) } grep { ($_->{event} // '') eq 'deadline_queue' } @$observed;
        push @$checks, ['threshold-over-every-relaunch', ($all->{trials} // -1) == $DEADLINE_TRIALS + 2 &&
            join(',', sort { $a <=> $b } @listed) eq join(',', sort { $a <=> $b } @measured) && @listed &&
            ($all->{minimum_us} // -1) == min(@listed) && ($all->{maximum_us} // -1) == max(@listed) &&
            ($below->{budget_ms} // 0) * 1000 < ($all->{minimum_us} // 0) && ($above->{budget_ms} // 0) * 1000 > ($all->{maximum_us} // 0)];
        # A successor keeps the deadline of its own admission, so after the operator's put it can be dispatched at most two budgets
        # later, plus the callback delay between the predecessor's deadline and its completion.
        my @dispatched = grep { $_->{second_dispatched} } map { $trials{$_} } @order;
        my $bound = @dispatched >= 1 ? 1 : 0;
        for my $event ($bound ? @dispatched : ()) {
            next if required($event, 'first_admitted_us') < required($event, 'put_at_us') &&
                required($event, 'put_to_dispatch_us') == required($event, 'dispatched_us') - required($event, 'put_at_us') &&
                0 < required($event, 'put_to_dispatch_us') &&
                required($event, 'put_to_dispatch_us') <= 2 * required($event, 'budget_ms') * 1000 +
                    max(0, required($event, 'admitted_us') - (required($event, 'first_admitted_us') + required($event, 'budget_ms') * 1000));
            $bound = 0;
            last;
        }
        push @$checks, ['put-to-dispatch-within-late-application-bound', $bound];
        push @$checks, ['followup-after-never-sent-has-no-stale-message', ($below->{followup_generation} // -1) == 3 &&
            ($below->{followup_stat} // '') eq 'COMM' && defined $below->{followup_amsg} && $below->{followup_amsg} eq ''];
        push @$checks, ['sent-deadline-without-never-sent-message', @dispatched >= 1 &&
            !grep { ($_->{amsg} // '') eq 'deadline before send' } @dispatched];
        push @$checks, ['above-threshold-queued-generation-sent-after-ready', ($above->{generation} // -1) == 2 &&
            $above->{second_dispatched} && ($above->{proxy_sets} // -1) == 2 && ($above->{stat} // '') eq 'COMM' &&
            ($above->{sevr} // '') eq 'INVALID'];
    } elsif ($case eq 'queued-simm') {
        my @rows = grep { ($_->{event} // '') eq 'queued_simm' } @$observed;
        my $absent = "\0absent";
        push @$checks, ['queued-simm-inventory', join(',', map { ($_->{mode} // $absent) . ' ' . ($_->{record} // $absent) } @rows) eq
            join(',', map { my $mode = $_; map { "$mode Records_Active$_" } @SIMM_KINDS } @SIMM_MODES)];
        for my $row (@rows) {
            my $deadline = required($row, 'mode') eq 'deadline' ? 1 : 0;
            my $kind = substr(required($row, 'record'), length 'Records_Active');
            my %value = (Ao => ['32.5', '31.5'], Longout => ['32', '31'], Int64out => ['9007199254740995', '9007199254740993'],
                         Stringout => ['latest-short', 'first-short'], Lso => ['latest-short', 'F' x 200]);
            exists $value{$kind} or die "unknown record kind $kind\n";
            my $expected = $value{$kind}[$deadline];
            my $label = "$row->{mode}-$kind";
            my ($paused, $switched, $retired) = map { $row->{$_} // 0 } qw(paused_at switched_at retired_at);
            push @$checks, ["$label-actual-queued-switch", ($row->{queued} // -1) == 1 && ($row->{retirement_pending} // -1) == 1 &&
                ($row->{count} // -1) == 2 && ($row->{bytes} // 0) > 0 && 0 < $paused && $paused < $switched &&
                ($deadline || $switched < $retired) ? 1 : 0];
            my $sent = $row->{sent};
            push @$checks, ["$label-completion-and-wire", ($row->{terminal} // -1) == ($deadline ? 2 : 1) &&
                defined $sent && ref $sent eq 'JSON::PP::Boolean' && ($sent ? 1 : 0) == ($deadline ? 0 : 1) &&
                ($row->{source_packets} // -1) == ($deadline ? 1 : 2) && ($row->{source_generations} // -1) == 2 &&
                ($row->{source_completions} // -1) == 2 && ($row->{flnk} // -1) == 2 &&
                defined $row->{readback} && $row->{readback} eq $expected ? 1 : 0];
            push @$checks, ["$label-message-monitor", $deadline ? (($row->{empty_comm_events} // 0) >= 1 &&
                ($row->{never_sent_events} // 0) >= 1 ? 1 : 0) : 1];
            next if $deadline;
            my $trace = decode_json(read_file("$dir/records-normal-$kind.retired.json"));
            my ($result) = grep { ($_->{code} // -1) == 4 } @{ $row->{timeline} || [] };
            $result ||= {};
            my ($held, $released) = map { $trace->{$_} // 0 } qw(held_ns released_ns);
            push @$checks, ["$label-actual-Retired-boundary", $trace->{held} && $trace->{released} &&
                defined $trace->{batch} && defined $result->{batch} && $trace->{batch} == $result->{batch} && $trace->{batch} == 1 &&
                (defined $trace->{epoch} ? defined $result->{epoch} && $trace->{epoch} == $result->{epoch} : !defined $result->{epoch}) &&
                $held < $paused * 1000 && $paused * 1000 < $switched * 1000 && $switched * 1000 < $released &&
                $released < $retired * 1000 && ($result->{at} // 0) < $paused ? 1 : 0];
        }
        for my $pair (['active-response-delay', 10], ['active-response-drop', 5]) {
            my ($name, $count) = @$pair;
            my @wire = map { JSON::PP->new->utf8->decode($_) } split /\n/, read_file("$dir/$name.stdout");
            my @requests = grep { ($_->{event} // '') eq 'fault_request' } @wire;
            my @responses = grep { ($_->{event} // '') eq 'fault_response' } @wire;
            push @$checks, ["$name-queued-simm-wire", @requests == $count && @responses == $count &&
                !grep({ ($_->{command} // -1) != 163 } @requests) &&
                join(',', map { $_->{request_id} } @requests) eq join(',', map { $_->{request_id} } @responses) ? 1 : 0];
        }
    } elsif ($case eq 'delayed-simm') {
        # The delayed processing whose SIMM changes to NO ends with WRITE / INVALID, one FLNK, no native generation and no
        # SET; the following processing sends exactly one SET, which completes with no alarm.
        my @rows = grep { ($_->{event} // '') eq 'delayed_simm' } @$observed;
        my $absent = "\0absent";
        push @$checks, ['delayed-simm-inventory', join(',', map { $_->{record} // $absent } @rows) eq
            join(',', map { "Records_Active$_" } @SIMM_KINDS) ? 1 : 0];
        my $is = sub { my ($row, $key, $value) = @_; return defined $row->{$key} && $row->{$key} eq $value ? 1 : 0 };
        for my $row (@rows) {
            my $kind = substr(required($row, 'record'), length 'Records_Active');
            push @$checks, ["$kind-delayed-simm-window", $is->($row, 'pact_after_process', 1) && $is->($row, 'simm_put_status', 0) &&
                $is->($row, 'pact_before_release', 1) ? 1 : 0];
            push @$checks, ["$kind-delayed-simm-completes", $is->($row, 'delayed_cleared', 1)];
            push @$checks, ["$kind-delayed-simm-write-invalid", $is->($row, 'delayed_stat', 'WRITE') && $is->($row, 'delayed_sevr', 'INVALID') ? 1 : 0];
            push @$checks, ["$kind-delayed-simm-flnk-once", $is->($row, 'delayed_flnk', 1)];
            push @$checks, ["$kind-delayed-simm-no-native-work", $is->($row, 'delayed_generations', 0) &&
                $is->($row, 'delayed_completions', 0) && $is->($row, 'delayed_sets', 0) ? 1 : 0];
            push @$checks, ["$kind-delayed-simm-next-one-set", $is->($row, 'next_cleared', 1) && $is->($row, 'next_sets', 1) &&
                $is->($row, 'next_generations', 1) && $is->($row, 'next_completions', 1) && $is->($row, 'next_flnk', 1) &&
                $is->($row, 'next_stat', 'NO_ALARM') && $is->($row, 'next_sevr', 'NO_ALARM') ? 1 : 0];
        }
        my @wire = map { JSON::PP->new->utf8->decode($_) } split /\n/, read_file("$dir/active-response-delay.stdout");
        my @requests = grep { ($_->{event} // '') eq 'fault_request' } @wire;
        my @responses = grep { ($_->{event} // '') eq 'fault_response' } @wire;
        push @$checks, ['active-response-delay-delayed-simm-wire', @requests == @SIMM_KINDS && @responses == @SIMM_KINDS &&
            !grep({ ($_->{command} // -1) != 163 } @requests) &&
            join(',', map { $_->{request_id} // $absent } @requests) eq join(',', map { $_->{request_id} // $absent } @responses) ? 1 : 0];
    } elsif ($case eq 'retirement-flow') {
        my $absent = "\0absent";
        my @rows = grep { ($_->{event} // '') eq 'input_retirement' } @$observed;
        push @$checks, ['retirement-inventory', join(',', map { ($_->{mode} // $absent) . ' ' . ($_->{record} // $absent) } @rows) eq
            join(',', map { my $mode = $_; map { "$mode Records_$_" } @RETIREMENT_KINDS } @RETIREMENT_MODES) ? 1 : 0];
        my $trace = sub { map { JSON::PP->new->utf8->decode($_) } split /\n/, read_file("$dir/$_[0].stdout") };
        my @wire = $trace->('retirement-response');
        my @progress = $trace->('retirement-progress');
        for my $pair (['source', \@wire, 102], ['independent', \@progress, 12]) {
            my ($name, $events, $count) = @$pair;
            my @requests = grep { ($_->{event} // '') eq 'fault_request' } @$events;
            my @responses = grep { ($_->{event} // '') eq 'fault_response' } @$events;
            push @$checks, ["retirement-$name-wire", @requests == $count && @responses == $count &&
                join(',', map { $_->{request_id} // $absent } @requests) eq join(',', map { $_->{request_id} // $absent } @responses) ? 1 : 0];
        }
        my $commands = sub { my ($command) = @_; scalar grep { ($_->{event} // '') eq 'fault_request' && ($_->{command} // -1) == $command } @wire };
        push @$checks, ['retirement-wire-commands', $commands->(163) == 60 && $commands->(160) == 42 &&
            scalar(grep { ($_->{event} // '') eq 'fault_controlled' && ($_->{mode} // '') eq 'drop-all' } @wire) == 6 ? 1 : 0];
        for my $row (@rows) {
            my $deadline = required($row, 'mode') eq 'deadline' ? 1 : 0;
            my $label = $row->{mode} . '-' . substr(required($row, 'record'), length 'Records_');
            my $single = $row->{single_bytes} // 0;
            push @$checks, ["$label-retirement-accounting", ($row->{held_count} // -1) == 2 && ($row->{held_bytes} // -1) == 2 * $single &&
                2 * $single > 0 && (!$deadline || ($row->{consumed_count} // -1) == 1 && ($row->{consumed_bytes} // -1) == $single) ? 1 : 0];
            my $sent = $row->{sent};
            my $recovered = $row->{retry_recovered};
            push @$checks, ["$label-retirement-outcome", ($row->{terminal} // -1) == ($deadline ? 2 : 1) &&
                defined $sent && ref $sent eq 'JSON::PP::Boolean' && ($sent ? 1 : 0) == ($deadline ? 0 : 1) &&
                ($row->{source_packets} // -1) == ($deadline ? 1 : 2) && ($row->{source_generations} // -1) == 3 &&
                ($row->{source_completions} // -1) == 3 && ($row->{flnk} // -1) == 3 &&
                defined $recovered && ref $recovered eq 'JSON::PP::Boolean' && $recovered ? 1 : 0];
            my ($started, $queued, $progressed, $released, $ended) =
                map { $row->{$_} // 0 } 'started_at', 'queued_at', 'progress_at', 'released_at', $deadline ? 'reap_at' : 'retired_at';
            push @$checks, ["$label-retirement-progress", 0 < $started && $started < $queued && $queued < $progressed &&
                $progressed < $released && $released < $ended &&
                scalar(grep { ($_->{event} // '') eq 'fault_request' && ($_->{command} // -1) == 160 &&
                    $queued * 1000 < required($_, 'monotonic_ns') && required($_, 'monotonic_ns') < $progressed * 1000 } @progress) == 1 ? 1 : 0];
            push @$checks, ["$label-retirement-message", !$deadline ||
                ($row->{empty_comm_events} // 0) >= 1 && ($row->{never_sent_events} // 0) >= 1 ? 1 : 0];
            my @packets = grep { ($_->{event} // '') eq 'fault_request' && $started * 1000 < required($_, 'monotonic_ns') &&
                required($_, 'monotonic_ns') < $released * 1000 } @wire;
            push @$checks, ["$label-retirement-blocked-wire", @packets == 1 && ($packets[0]{command} // -1) == 160 ? 1 : 0];
            next if $deadline;
            my $receipt = decode_json(read_file("$dir/records-$label.retired.json"));
            my ($result) = grep { ($_->{code} // -1) == 4 && ($_->{at} // 0) >= $started } @{ $row->{timeline} || [] };
            $result ||= {};
            my $same = sub { my ($left, $right) = @_; defined $left ? defined $right && $left == $right : !defined $right };
            push @$checks, ["$label-retirement-genuine-boundary", $same->($receipt->{batch}, $result->{batch}) &&
                $same->($receipt->{epoch}, $result->{epoch}) && ($result->{at} // 0) < $queued &&
                ($receipt->{held_ns} // 0) < $queued * 1000 && $queued * 1000 < $released * 1000 &&
                $released * 1000 <= ($receipt->{released_ns} // 0) && ($receipt->{released_ns} // 0) < ($row->{retired_at} // 0) * 1000 ? 1 : 0];
        }
    } elsif ($case eq 'stop-inflight') {
        my ($stop) = grep { ($_->{event} // '') eq 'stop_inflight' } @$observed;
        $stop ||= {};
        my @rows = @{ $stop->{records} || [] };
        my $alarmed = @rows == 11 && ($stop->{stopped} // -1) == 11 && ($stop->{idle} // -1) == 11 ? 1 : 0;
        for my $row ($alarmed ? @rows : ()) {
            next if required($row, 'pact') == 0 && required($row, 'stat') eq 'COMM' && required($row, 'sevr') eq 'INVALID' &&
                is_false(required($row, 'published'));
            $alarmed = 0;
            last;
        }
        push @$checks, ['stop-inflight-every-record-completes-with-alarm', $alarmed];
        push @$checks, ['stop-inflight-waveform-busy-clear', ($stop->{waveform_busy} // -1) == 0 &&
            scalar(grep { required($_, 'record') =~ /Waveform\z/ && required($_, 'busy') == 0 } @rows) ? 1 : 0];
        push @$checks, ['stop-inflight-completion-and-FLNK-once-each', ($stop->{completions_delta} // -1) == 11 &&
            ($stop->{flnk_delta} // -1) == 11];
        my @timeline = @{ $stop->{timeline} || [] };
        my @codes = map { required($_, 'code') } @timeline;
        # One generation is on the worker channel and ten wait in the queue; no native result precedes the stop.
        push @$checks, ['stop-inflight-one-sent-and-ten-queued-at-stop', scalar(grep { $_ == 14 } @codes) &&
            ($stop->{pending_at_stop} // -1) == 11 && ($stop->{held_queued} // -1) == 10 &&
            !scalar(grep { required($_, 'code') == 4 && required($_, 'at') < ($stop->{stop_at_us} // 0) } @timeline) ? 1 : 0];
        push @$checks, ['stop-inflight-drain-succeeds-and-worker-reaped', is_false($stop->{drain_failed}) &&
            ($stop->{state} // -1) == 4 && is_true($stop->{settled}) && ($stop->{reap_at_us} // 0) > 0 &&
            ($stop->{retirement_pending_after} // -1) == 0 ? 1 : 0];
    } elsif ($case eq 'stop-queued' || $case eq 'rebuild') {
        # A stop with a predecessor that waits for its retirement and a Base successor queued behind it. The checks apply only when
        # the program observed the reprocess before the stop; a missing event without a failure line of the program means that the
        # stop under test failed, which the checks judge.
        my ($found) = grep { ($_->{event} // '') eq 'stop_queued' } @$observed;
        my $stop = $found || {};
        my $before_wait = index(read_file("$dir/records.stderr"), 'record test failed after') >= 0;
        if (($stop->{wait_exit} // '') !~ /^(?:queued|rejected)\z/ && ($found || $before_wait)) {
            write_file("$dir/record-observations.json", JSON::PP->new->canonical->pretty->encode($observed));
            die "the run stopped without an observed Base reprocess\n";
        }
        push @$checks, ['stop-with-retirement-pending-and-queued-successor', is_true($stop->{queued_successor}) &&
            ($stop->{held_retirement_pending} // -1) == 1 && ($stop->{held_queued} // -1) == 1 ? 1 : 0];
        push @$checks, ['queued-successor-completes-stopping-once', ($stop->{generation} // -1) == 2 && ($stop->{pact} // -1) == 0 &&
            ($stop->{sevr} // '') eq 'INVALID' && ($stop->{flnk_delta} // -1) == 2 && ($stop->{completions_delta} // -1) == 2 &&
            ($stop->{proxy_sets} // -1) == 1 ? 1 : 0];
        push @$checks, ['stopping-successor-has-no-never-sent-message', defined $stop->{amsg} && $stop->{amsg} eq '' ? 1 : 0];
        push @$checks, ['queue-report-counters', join(',', queue_counters("$dir/records.stdout")) eq '0,1,0' ? 1 : 0];
        push @$checks, ['drain-succeeds-before-predecessor-reap', is_false($stop->{drain_failed}) && is_true($stop->{settled}) ? 1 : 0];
        if ($case eq 'rebuild') {
            # The second activation of the same process: a new worker, the first one gone, and report counters that start at zero.
            my ($rebuilt) = grep { ($_->{event} // '') eq 'rebuild' } @$observed;
            $rebuilt ||= {};
            my @counters = queue_counter_lines("$dir/records.stdout");
            push @$checks, ['rebuild-second-activation-new-worker', ($rebuilt->{second_activation} // -1) == ($rebuilt->{first_activation} // 0) + 1 &&
                is_true($rebuilt->{first_worker_gone}) && ($rebuilt->{second_worker} // 0) > 0 &&
                $rebuilt->{second_worker} != ($rebuilt->{first_worker} // 0) ? 1 : 0];
            push @$checks, ['rebuild-new-scheduler-counters', @counters >= 2 && $counters[0] eq '0,1,0' && $counters[-1] eq '0,0,0' ? 1 : 0];
        }
    } elsif ($case eq 'rebuild-maximum') {
        # The stop of the case rebuild with maximum-capacity long strings: a retirement-pending SET, a SET queued behind it and an
        # unfinished GET of the same address, then a second activation that reads what the agent holds and writes a new value.
        my ($found) = grep { ($_->{event} // '') eq 'stop_queued' } @$observed;
        my $stop = $found || {};
        my ($rebuilt) = grep { ($_->{event} // '') eq 'rebuild' } @$observed;
        $rebuilt ||= {};
        my ($maximum) = grep { ($_->{event} // '') eq 'rebuild_maximum' } @$observed;
        $maximum ||= {};
        push @$checks, ['maximum-stop-with-retirement-pending-queued-SET-and-unfinished-GET', is_true($stop->{queued_successor}) &&
            ($stop->{held_retirement_pending} // -1) == 1 && ($stop->{held_queued} // 0) >= 1 && is_true($stop->{get_held}) &&
            ($stop->{held_bytes} // 0) >= 2 * $MAXIMUM_BYTES && ($stop->{completions_at_stop} // -1) == 1 ? 1 : 0];
        push @$checks, ['maximum-queued-SET-completes-stopping-once', ($stop->{generation} // -1) == 2 && ($stop->{pact} // -1) == 0 &&
            ($stop->{sevr} // '') eq 'INVALID' && ($stop->{flnk_delta} // -1) == 2 && ($stop->{proxy_sets} // -1) == 1 &&
            defined $stop->{amsg} && $stop->{amsg} eq '' ? 1 : 0];
        push @$checks, ['maximum-GET-completes-stopping-once', ($stop->{get_pact} // -1) == 0 && ($stop->{get_sevr} // '') eq 'INVALID' &&
            ($stop->{get_flnk_delta} // -1) == 1 && ($stop->{completions_delta} // -1) == 3 ? 1 : 0];
        push @$checks, ['maximum-GET-publishes-no-partial-value', ($stop->{get_udf} // 0) == 1 && ($stop->{get_len} // 2) <= 1 &&
            ($stop->{get_first} // -1) == 0 ? 1 : 0];
        push @$checks, ['maximum-drain-succeeds-and-state-stopped', is_false($stop->{drain_failed}) && is_true($stop->{settled}) &&
            ($stop->{state} // -1) == $STOPPED ? 1 : 0];
        push @$checks, ['rebuild-second-activation-new-worker', ($rebuilt->{second_activation} // -1) == ($rebuilt->{first_activation} // 0) + 1 &&
            is_true($rebuilt->{first_worker_gone}) && ($rebuilt->{second_worker} // 0) > 0 &&
            $rebuilt->{second_worker} != ($rebuilt->{first_worker} // 0) ? 1 : 0];
        push @$checks, ['maximum-agent-holds-first-SET-not-queued-SET', is_true($maximum->{stored_first}) &&
            ($maximum->{stored_len} // -1) == $MAXIMUM_BYTES + 1 ? 1 : 0];
        push @$checks, ['maximum-SET-and-GET-after-reload', is_true($maximum->{reloaded}) &&
            ($maximum->{reloaded_len} // -1) == $MAXIMUM_BYTES + 1 ? 1 : 0];
    } elsif ($case eq 'rebuild-drained') {
        # A shutdown with one record completion held in the Base callback queue and released within the drain attempt, then a
        # second activation of the same process.
        my ($found) = grep { ($_->{event} // '') eq 'drained_shutdown' } @$observed;
        my $drain = $found || {};
        my ($rebuilt) = grep { ($_->{event} // '') eq 'rebuild' } @$observed;
        $rebuilt ||= {};
        push @$checks, ['drained-completion-held-in-Base-at-stop', is_true($drain->{stopping_observed}) &&
            is_true($drain->{waiting_at_release}) && ($drain->{held_active} // -1) == 1 && ($drain->{held_queued} // -1) == 1 &&
            ($drain->{held_entered} // -1) == 0 && is_false($drain->{held_drain_failed}) ? 1 : 0];
        push @$checks, ['drained-release-within-drain-attempt', is_true($drain->{exit_observed}) &&
            ($drain->{release_after_exit_us} // 0) >= $DRAINED_RELEASE_US &&
            ($drain->{release_after_exit_us} // 10**9) < $DRAIN_BUDGET_MS * 1000 &&
            ($drain->{finish_after_release_us} // 10**9) < $DRAIN_BUDGET_MS * 1000 - $DRAINED_RELEASE_US ? 1 : 0];
        push @$checks, ['drained-completion-finalized-once-and-stopped', ($drain->{completions_delta} // -1) == 1 &&
            is_false($drain->{drain_failed}) && ($drain->{contexts} // -1) == 0 && ($drain->{state} // -1) == $STOPPED ? 1 : 0];
        push @$checks, ['rebuild-second-activation-new-worker', ($rebuilt->{second_activation} // -1) == ($rebuilt->{first_activation} // 0) + 1 &&
            is_true($rebuilt->{first_worker_gone}) && ($rebuilt->{second_worker} // 0) > 0 &&
            $rebuilt->{second_worker} != ($rebuilt->{first_worker} // 0) ? 1 : 0];
    } elsif ($case eq 'rebuild-abandoned') {
        # A shutdown whose record drain expires with one completion held in the Base callback queue, then a reload of the same
        # process: the records of DTYP snmp3 in the two databases are refused, and no activation or worker starts.
        my $snmp3 = 0;
        for my $file ('records.db', 'record-output.db') {
            $snmp3 += () = read_file("$ROOT/tests/rewrite/db/$file") =~ /field\(DTYP,\s*"snmp3"\)/g;
        }
        my ($found) = grep { ($_->{event} // '') eq 'abandoned_rebuild' } @$observed;
        my $reload = $found || {};
        push @$checks, ['abandoned-completion-finalized-once-and-incomplete', any_event($observed, 'queued_shutdown',
            qw(storage_retained_until_cleanup abandoned_finalized_once restart_rejected))];
        push @$checks, ['abandoned-reload-records-refused', $snmp3 > 0 && ($reload->{snmp3_records} // -1) == $snmp3 &&
            ($reload->{refused_records} // -1) == $snmp3 ? 1 : 0];
        push @$checks, ['abandoned-reload-starts-no-worker', ($reload->{init_state} // -1) == $INCOMPLETE_STOPPED &&
            is_false($reload->{init_admission}) && defined $reload->{first_activation} &&
            ($reload->{second_activation} // -1) == $reload->{first_activation} &&
            ($reload->{second_created} // -1) == ($reload->{first_created} // -2) && ($reload->{queued_batches} // -1) == 0 &&
            is_true($reload->{restart_rejected}) ? 1 : 0];
        push @$checks, ['abandoned-reload-contexts-zero', ($reload->{init_contexts} // -1) == 0 && ($reload->{stop_contexts} // -1) == 0 &&
            ($reload->{cleanup_contexts} // -1) == 0 && ($reload->{stop_state} // -1) == $INCOMPLETE_STOPPED ? 1 : 0];
    } elsif ($case eq 'reply-time') {
        reply_time_checks($checks, $observed, $dir);
    } elsif ($case eq 'wake-loop') {
        # The wake rules of the servicing loop and of the idle worker: how often they pass while idle, and how long each wake takes.
        my @cells = grep { ($_->{event} // '') eq 'wake_loop' } @$observed;
        my $cell = @cells == 1 ? $cells[0] : {};
        my $list = sub { my ($name) = @_; return ref $cell->{$name} eq 'ARRAY' ? @{ $cell->{$name} } : () };
        my $within = sub { my ($low, $high, @values) = @_; return !grep { !($low <= $_ && $_ <= $high) } @values };
        push @$checks, ['wake-loop-observed', @cells == 1 && ($cell->{records} // -1) == $WAKE_RECORDS ? 1 : 0];
        push @$checks, ['idle-service-passes-within-bound', ($cell->{idle_us} // 0) >= 9500000 &&
            ($cell->{idle_passes} // 10**9) <= $WAKE_IDLE_PASSES ? 1 : 0];
        # The lines of the workers: the idle lines of each worker (its count and its time), and the times of the native completions.
        my (%idle, @completions);
        for my $line (split /\n/, read_file("$dir/workers.stderr")) {
            my @parts = split ' ', $line;
            if (@parts == 7 && $parts[0] eq 'worker_loop' && $parts[1] eq 'idle') {
                $parts[2] =~ /^\d+\z/ && $parts[3] =~ /^\d+\z/ or die "idle line of the worker without its numbers\n";
                push @{ $idle{ $parts[6] } }, [$parts[3] + 0, $parts[2] + 0];
            } elsif (@parts >= 7 && $parts[0] eq 'native_event' && $parts[1] eq 'terminal') {
                $parts[6] =~ /^\d+\z/ or die "completion line of the worker without its time\n";
                push @completions, $parts[6] + 0;
            }
        }
        # The iterations of one worker between two consecutive idle lines, normalised to 10 s.
        my @rates;
        for my $samples (values %idle) {
            for my $index (1 .. $#$samples) {
                my $elapsed = $samples->[$index][0] - $samples->[$index - 1][0];
                push @rates, ($samples->[$index][1] - $samples->[$index - 1][1]) * 10000000 / $elapsed
                    if 9500000 <= $elapsed && $elapsed <= 10500000;
            }
        }
        push @$checks, ['worker-idle-iterations-within-bound', @rates >= 1 && $within->(0, $WAKE_WORKER_IDLE_ITERATIONS, @rates) ? 1 : 0];
        my @results = $list->('result_us');
        push @$checks, ['single-read-completes-without-waiting-for-the-poll', @results == 10 && $within->(1, $WAKE_RESULT_BOUND_US, @results) ? 1 : 0];
        # Each accepted result, paired with the latest completion before it in the order of the lines (a result without one fails).
        my @gaps;
        for my $accepted ($list->('result_accepted_us')) {
            my @earlier = grep { $_ <= $accepted } @completions;
            push @gaps, @earlier ? $accepted - $earlier[-1] : -1;
        }
        push @$checks, ['result-frame-accepted-within-2ms-of-completion', @gaps == 10 && $within->(0, $WAKE_RESULT_FRAME_US, @gaps) ? 1 : 0];
        my @reaps = $list->('reap_us');
        my @deltas = $list->('hangup_pass_deltas');
        push @$checks, ['hung-up-channel-reaps-at-once-without-spinning', @reaps == 3 && $within->(1, $WAKE_REAP_BOUND_US, @reaps) &&
            @deltas == 3 && $within->(0, $WAKE_HANGUP_PASSES, @deltas) ? 1 : 0];
        my $active = $cell->{active_at_stop} // 0;
        my $queued_us = $cell->{all_queued_us} // 0;
        # The loop hands the remaining contexts over before it waits again. The order of its calls, recorded by gdb, shows
        # this; a time would not, because another wake can end the wait of a loop that left contexts behind.
        my ($again, $calls) = service_order("$dir/loop-order.gdb");
        # A record with too few calls shows no order; the control row of the next check requires this one.
        push @$checks, ['loop-order-recorded', $calls >= $ORDER_CALLS ? 1 : 0];
        push @$checks, ['burst-of-contexts-handed-over-in-one-wake', $active > 128 && ($cell->{pending_seen} // -1) == 0 &&
            ($cell->{queued_seen} // 0) + ($cell->{running_seen} // 0) == $active && 0 < $queued_us && $again > 0 ? 1 : 0];
        my $return_us = $cell->{release_to_return_us} // 0;
        push @$checks, ['stop-settles-when-locks-release', is_true($cell->{still_stopping_at_release}) && 0 < $return_us &&
            $return_us <= 100000 && ($cell->{completions_delta} // -1) == ($cell->{active_at_stop} // -2) &&
            ($cell->{active_after} // -1) == 0 ? 1 : 0];
    } elsif ($case eq 'repeat-detach') {
        repeat_detach_checks($checks, $observed);
    } elsif ($case eq 'live-detach') {
        # One execution replaces links while requests run, one during the record drain of a stop with a full callback queue.
        my %cells = map { (required($_, 'phase') => $_) } grep { ($_->{event} // '') eq 'live_detach' } @$observed;
        my ($live, $drain) = ($cells{live} || {}, $cells{drain} || {});
        my ($live_alarms, $drain_alarms) = map { ref $_->{alarms} eq 'ARRAY' ? join(',', map { $_ // '' } @{ $_->{alarms} }) : '' } $live, $drain;
        my $expected = "$COMM_INVALID,$COMM_INVALID";
        push @$checks, ['live-replacement-refused-while-request-in-flight', keys(%cells) == 2 && ($live->{active_before} // -1) == 2 &&
            is_true($live->{in_flight_refused}) && is_true($live->{in_flight_intact}) ? 1 : 0];
        push @$checks, ['in-flight-request-completes-once-after-refusal', ($live->{open_after} // -1) == 0 &&
            ($live->{completions_delta} // -1) == 2 && $live_alarms eq $expected ? 1 : 0];
        push @$checks, ['live-replacement-refused-idle-and-after-operator-stop', is_true($live->{idle_refused}) &&
            is_true($live->{idle_intact}) && is_true($live->{stopped_refused}) && is_true($live->{stopped_intact}) &&
            is_false($live->{entry_open}) && is_false($live->{detach_allowed}) ? 1 : 0];
        push @$checks, ['live-replacement-refused-during-record-drain', ($drain->{active_before} // -1) == 2 &&
            is_true($drain->{in_flight_refused}) && is_true($drain->{in_flight_intact}) && is_true($drain->{still_stopping_at_attempt}) &&
            ($drain->{pending_during} // -1) == 2 && is_true($drain->{during_drain_refused}) && is_true($drain->{during_drain_intact}) &&
            ($drain->{open_after} // -1) == 0 && ($drain->{completions_delta} // -1) == 2 && $drain_alarms eq $expected &&
            is_false($drain->{drain_failed}) ? 1 : 0];
    } elsif ($case eq 'stop-downstream') {
        # One execution holds the downstream lock across the runtime stop, one holds it through the IOC shutdown.
        my %stops = map { (required($_, 'mode') => $_) } grep { ($_->{event} // '') eq 'stop_downstream' } @$observed;
        my ($stop, $shutdown) = ($stops{stop} || {}, $stops{shutdown} || {});
        push @$checks, ['downstream-link-is-external-and-connected', scalar(keys %stops) == 2 &&
            !scalar(grep { !(is_true($_->{link_connected}) && is_true($_->{separate_lockset})) } values %stops) ? 1 : 0];
        my @rows = @{ $stop->{records} || [] };
        # The lock is held past the drain budget; the stop neither waits for it nor fails its drain.
        my $held = is_false($stop->{still_running_at_release}) && ($stop->{state_while_held} // -1) == 4 &&
            is_false($stop->{drain_failed_while_held}) && ($stop->{completions_while_held} // -1) == 11 &&
            0 < ($stop->{stop_duration_us} // 0) && ($stop->{stop_duration_us} // 0) < $STOP_BOUND_MS * 1000 &&
            ($stop->{release_at_us} // 0) - ($stop->{stop_at_us} // 0) > $DRAIN_BUDGET_MS * 1000 &&
            ($stop->{stopped} // -1) == 11 && ($stop->{idle} // -1) == 11 && @rows == 11 ? 1 : 0;
        for my $row ($held ? @rows : ()) {
            next if required($row, 'pact') == 0 && required($row, 'sevr') eq 'INVALID';
            $held = 0;
            last;
        }
        push @$checks, ['held-downstream-does-not-hold-the-stop', $held];
        # Eleven processings, one per link: a repeated FLNK on one link is absorbed by Base, which keeps one pending put per CA
        # link, so once-per-record is proven by the completion count and the case stop-inflight.
        push @$checks, ['eleven-downstream-processings-after-release', ($stop->{external_while_held} // -1) == 0 &&
            ($stop->{external_after_release} // -1) == 11 ? 1 : 0];
        # Through the IOC shutdown the stop of the module completes first; Base then waits for the downstream lock.
        push @$checks, ['shutdown-snmp3-stop-completes-before-held-downstream', is_true($shutdown->{still_running_at_release}) &&
            ($shutdown->{state_while_held} // -1) == 4 && is_false($shutdown->{drain_failed_while_held}) &&
            ($shutdown->{completions_while_held} // -1) == 11 && ($shutdown->{reap_at_us} // 0) > 0 &&
            ($shutdown->{external_while_held} // -1) == 0 &&
            ($shutdown->{stop_duration_us} // 0) > $DRAIN_BUDGET_MS * 1000 ? 1 : 0];
    } elsif ($case eq 'stop-enqueue-failed') {
        # One execution for each release mode of the blocked callback queue: inside the stop bound, after it, and after the drain budget.
        my %stops = map { (required($_, 'mode') => $_) } grep { ($_->{event} // '') eq 'stop_enqueue_failed' } @$observed;
        my @cleanups = grep { ($_->{event} // '') eq 'stop_enqueue_failed_cleanup' } @$observed;
        my ($within, $late, $after) = ($stops{within} || {}, $stops{late} || {}, $stops{after} || {});
        # The eleven rows of the stop, each satisfying the test.
        my $rows_hold = sub {
            my ($stop, $test) = @_;
            my @rows = @{ $stop->{records} || [] };
            return @rows == 11 && !scalar(grep { !$test->($_) } @rows) ? 1 : 0;
        };
        my $alarmed = sub { required($_[0], 'pact') == 0 && required($_[0], 'sevr') eq 'INVALID' };
        push @$checks, ['enqueue-failed-stop-retries-every-refused-completion', scalar(keys %stops) == 3 &&
            !scalar(grep { !(is_true($_->{retrying}) && ($_->{held_active} // -1) == 11 && ($_->{held_pending} // -1) == 11 &&
                ($_->{held_queued} // -1) == 0 && ($_->{enqueue_failures_delta} // 0) >= 11) } ($within, $late, $after)) ? 1 : 0];
        # A stop shorter than the supervisor bound proves the runtime thread was still running at the release: it leaves its bound
        # early only once every borrowed terminal has been released by a completion.
        push @$checks, ['release-within-budget-completes-every-record-once', is_true($within->{still_stopping_at_release}) &&
            is_false($within->{drain_failed}) && 0 < ($within->{stop_duration_us} // 0) &&
            ($within->{stop_duration_us} // 0) < $STOP_BOUND_MS * 1000 && ($within->{state} // -1) == 4 &&
            ($within->{completions_delta} // -1) == 11 && ($within->{flnk_delta} // -1) == 11 &&
            ($within->{stopped} // -1) == 11 && ($within->{idle} // -1) == 11 && ($within->{waveform_busy} // -1) == 0 &&
            $rows_hold->($within, sub { $alarmed->($_[0]) && is_false(required($_[0], 'published')) }) ? 1 : 0];
        # The refused completions are retried on a bounded timer (the loop passes on it, neither idle nor spinning) and the release
        # is noticed without waiting for the stop bound.
        push @$checks, ['enqueue-retry-passes-on-timer-without-spinning', ($within->{window_us} // 0) >= 250000 &&
            10 <= ($within->{window_passes} // 0) && ($within->{window_passes} // 0) <= 100 ? 1 : 0];
        # A stop settles within 50 ms of the last released terminal, and the drain closes entry within 5 ms of it.
        push @$checks, ['release-settles-stop-without-waiting-for-bound',
            0 <= ($within->{last_completion_to_return_us} // 1000000000) && ($within->{last_completion_to_return_us} // 1000000000) <= 50000 ? 1 : 0];
        push @$checks, ['drain-returns-on-completion-wake',
            0 <= ($late->{last_completion_to_drain_end_us} // 1000000000) && ($late->{last_completion_to_drain_end_us} // 1000000000) <= 5000 ? 1 : 0];
        # The release lands after the supervisor stop bound and before the drain budget ends, so only the drain can still enqueue
        # the refused completions.
        my $held_us = ($late->{release_at_us} // 0) - ($late->{stop_at_us} // 0);
        push @$checks, ['release-after-stop-bound-completes-every-record-once', is_true($late->{still_stopping_at_release}) &&
            is_false($late->{drain_failed}) && $STOP_BOUND_MS * 1000 < $held_us && $held_us < ($STOP_BOUND_MS + $DRAIN_BUDGET_MS) * 1000 &&
            ($late->{state} // -1) == 4 && ($late->{completions_delta} // -1) == 11 && ($late->{flnk_delta} // -1) == 11 &&
            ($late->{stopped} // -1) == 11 && ($late->{idle} // -1) == 11 && $rows_hold->($late, $alarmed) ? 1 : 0];
        push @$checks, ['release-after-expiry-fails-drain-and-retains-records', is_true($after->{expired_before_release}) &&
            is_true($after->{returned_before_release}) && is_true($after->{drain_failed}) && ($after->{state} // -1) == 5 &&
            is_false($after->{restart_accepted}) && ($after->{completions_delta} // -1) == 0 && ($after->{flnk_delta} // -1) == 0 &&
            ($after->{active_after} // -1) == 11 && ($after->{idle} // -1) == 0 &&
            $rows_hold->($after, sub { required($_[0], 'pact') == 1 }) ? 1 : 0];
        push @$checks, ['retained-records-finalized-once-at-cleanup', @cleanups == 3 &&
            !scalar(grep { !(($_->{contexts} // -1) == 0 && ($_->{completions} // -1) == 11) } @cleanups) &&
            ($after->{completions_delta} // -1) == 0 ? 1 : 0];
    } elsif ($case eq 'policy') {
        # Five output kinds in the live and the simulation modes, the six input kinds with a failing source switch, and the counts of
        # the GET and SET requests that the dropping fault proxy saw.
        my @policies = grep { ($_->{event} // '') eq 'output_policy' } @$observed;
        push @$checks, ['actual-five-output-ivoa-completion', scalar(grep { !is_true($_->{simulation}) && ($_->{oopt} // -1) == 0 } @policies) == 15 &&
            !scalar(grep { !(is_true($_->{terminal_released_once}) && is_true($_->{latest_requested_preserved})) } @policies) ? 1 : 0];
        push @$checks, ['actual-five-output-simulation-bypass', scalar(grep { is_true($_->{simulation}) } @policies) == 5 ? 1 : 0];
        my %choices = map { ($_->{oopt} => 1) } grep { $_->{oopt} } @policies;
        push @$checks, ['actual-all-live-oopt-choices', join(',', sort { $a <=> $b } keys %choices) eq '1,2,3,4,5' ? 1 : 0];
        push @$checks, ['actual-five-output-sync-and-delayed-simulation', scalar(grep { ($_->{event} // '') eq 'output_simulation' &&
            is_false($_->{native_admission}) } @$observed) == 10 ? 1 : 0];
        push @$checks, ['actual-five-first-pass-ivov', scalar(grep { ($_->{event} // '') eq 'output_ivov' &&
            is_true($_->{wire_readback_exact}) } @$observed) == 5 ? 1 : 0];
        push @$checks, ['actual-five-first-pass-continue-and-no-drive', scalar(grep { ($_->{event} // '') eq 'output_first_policy' } @$observed) == 10 ? 1 : 0];
        push @$checks, ['actual-ao-drive-oval-wire', any_event($observed, 'output_drive', qw(drive_clipped oval_wire_exact))];
        push @$checks, ['actual-lso-dol-and-Base-capacity-boundary', scalar(grep { ($_->{event} // '') eq 'output_dol' &&
            is_true($_->{supervisory_ignores_dol}) && ($_->{closed_loop_data_bytes} // -1) == 200 && ($_->{source_data_bytes} // -1) == 300 &&
            ($_->{base_prepared_data_bytes} // -1) == 255 && is_true($_->{wire_readback_exact}) } @$observed) ? 1 : 0];
        my @switches = grep { ($_->{event} // '') eq 'input_source_switch' } @$observed;
        my %switched = map { (($_->{record} // "\0absent") => 1) } @switches;
        push @$checks, ['actual-six-input-failing-source-switch', keys(%switched) == 6 && !scalar(grep { !(is_true($_->{native_failure_alarm}) &&
            is_true($_->{siol_selected}) && is_true($_->{terminal_released_once}) && is_false($_->{native_publication}) &&
            is_true($_->{normal_failure_preserved}) && is_false($_->{ownerless_admission})) } @switches) ? 1 : 0];
        my @requests = grep { ($_->{event} // '') eq 'fault_request' } events(read_file("$dir/record-response-drop.stdout"));
        push @$checks, ['actual-policy-GET-count', scalar(grep { ($_->{command} // -1) == 160 } @requests) == 12 ? 1 : 0];
        push @$checks, ['actual-policy-SET-count', scalar(grep { ($_->{command} // -1) == 163 } @requests) == 38 ? 1 : 0];
    } elsif ($case eq 'alarms') {
        # Eleven record kinds time out natively before the record deadline; a separate 1 ms record deadline is an IPC Deadline.
        push @$checks, ['actual-native-timeout-terminal', scalar(grep { ($_->{event} // '') eq 'native_terminal' &&
            ($_->{outcome} // -1) == 6 && ($_->{native_code} // -1) == 2 && ($_->{error_status} // -1) == 0 &&
            ($_->{error_index} // -1) == 0 } @$observed) == 11 ? 1 : 0];
        push @$checks, ['actual-eleven-native-timeouts', count_events($observed, 'native_timeout', 'communication_alarm') == 11 ? 1 : 0];
        push @$checks, ['actual-record-deadline', any_event($observed, 'record_deadline', 'communication_alarm')];
        push @$checks, ['actual-deadline-terminal', scalar(grep { ($_->{event} // '') eq 'native_terminal' &&
            ($_->{record} // '') eq 'Records_Deadline' && ($_->{outcome} // -1) == 2 } @$observed) ? 1 : 0];
        my @dropped = grep { ($_->{event} // '') eq 'fault_dropped' } events(read_file("$dir/record-response-drop.stdout"));
        push @$checks, ['actual-UDP-responses-dropped', @dropped >= 11 ? 1 : 0];
    } elsif ($case eq 'edges') {
        push @$checks, ['actual-input-edges', any_event($observed, 'input_edges', qw(precision_rejected binary_exact))];
        my $order = 0;
        for my $event (@$observed) {
            next unless ($event->{event} // '') eq 'base_order';
            $order = 1 if ($event->{flnk_source_pact} // -1) == 1 && ($event->{target_completions} // -1) == 1;
        }
        push @$checks, ['actual-Base-FLNK-order', $order];
        push @$checks, ['actual-six-input-simulation', count_events($observed, 'simulation_bypass', 'terminal_released') == 6];
        push @$checks, ['actual-normal-mode-native-publication', count_events($observed, 'simulation_bypass', 'normal_native_published') == 4];
        my $output = 0;
        for my $event (@$observed) {
            next unless ($event->{event} // '') eq 'output_edges';
            $output = 1 if ($event->{rounding_modes} // -1) == 4 && ($event->{wire_bit_fixtures} // -1) == 36 && $event->{invalid_set_rejected};
        }
        push @$checks, ['actual-output-edges', $output];
        my $payload = 0;
        for my $event (@$observed) {
            next unless ($event->{event} // '') eq 'max_payload_queue';
            $payload = 1 if ($event->{data_bytes} // -1) == 32766 && $event->{rejected_without_admission} && $event->{retained_before_release};
        }
        push @$checks, ['actual-max-payload-queue', $payload];
    }
    return;
}

# The time stamps of the case reply-time. The checks, their inputs and their sources are in the README, Reply time checks.
# A check whose rows the program did not print fails, and every other check is judged on its own rows; a failed check keeps
# the rows that it read.
sub reply_time_checks {
    my ($checks, $observed, $dir) = @_;
    my (%row, %count, %ended, %round);
    for my $event (@$observed) {
        my $name = $event->{event} // '';
        $count{$name}++;
        $row{ $event->{set} }{ $event->{record} } = $event if $name eq 'reply_time';
        $ended{ $event->{record} } = $event if $name eq 'reply_time_ended';
        $round{ $event->{record} } = $event if $name eq 'reply_time_subscription';
    }
    my @named = grep { ($_->{event} // '') eq 'reply_time_state' } @$observed;
    my ($group) = grep { ($_->{event} // '') eq 'reply_time_group' } @$observed;
    my ($refused) = grep { ($_->{event} // '') eq 'reply_time_refused' } @$observed;
    my ($simulated) = grep { ($_->{event} // '') eq 'reply_time_simulated' } @$observed;
    my ($after) = grep { ($_->{event} // '') eq 'reply_time_after_simulation' } @$observed;
    my ($clock) = grep { ($_->{event} // '') eq 'reply_time_clock' } @$observed;
    my @answered = (@TIME_INPUTS, @TIME_OUTPUTS, 'Error');
    my $judge = sub {
        my ($name, $rows, $condition) = @_;
        my $passed = !(grep { !$_ } @$rows) && $condition->() ? 1 : 0;
        push @$checks, [ $name, $passed, $passed ? () : JSON::PP->new->canonical->encode($rows) ];
        return;
    };
    my $device = sub { return [ map { $row{Device}{$_} } @_ ] };

    my $complete = ($count{reply_time} // 0) == 2 * (@answered + 1) + 6 && $row{Device}{Report} && $row{Device}{Rejected} && $row{Device}{Linked} && $row{Device}{LinkedText} &&
        $row{Device}{SilentOut} && $row{Device}{SilentText} && keys(%round) == @TIME_SUBSCRIBED + 1 &&
        @named == 3 && $group && $refused && $simulated && $after && $clock && keys(%ended) == 4 &&
        !grep { my $set = $_; grep { !$row{$set}{$_} } @answered, 'Silent' } qw(Device Base);
    push @$checks, ['reply-time-observed', $complete ? 1 : 0, $complete ? () : JSON::PP->new->canonical->encode(\%count)];

    my ($low, $high) = $clock ? sort { $a <=> $b } @{ $clock->{offsets_ns} } : ();
    # The events of one name that a proxy of the case reports, by their monotonic time.
    my $reported = sub {
        my ($proxy, $name) = @_;
        return map { $_->{monotonic_ns} } grep { ($_->{event} // '') eq $name } events(read_file("$dir/$proxy.stdout"));
    };
    my @replies = $reported->('record-response-pass', 'fault_response');
    my $replies = sub { my ($event) = @_; return grep { $_ >= $event->{started_us} * 1000 && $_ <= ($event->{ended_us} + 1) * 1000 } @replies };
    my $equal = sub { my @names = @_; return !grep { !is_true($_->{received}) || $_->{time_ns} != $_->{received_ns} } map { $row{Device}{$_} } @names };
    my $current = sub { my ($event) = @_; return $event->{processed_after_ns} <= $event->{time_ns} && $event->{time_ns} <= $event->{processed_before_ns} };

    my @both = map { my $set = $_; map { $row{$set}{$_} } @answered, 'Silent' } qw(Device Base);
    $judge->('frame-time-present', \@both, sub {
        return !grep { my $set = $_; (grep { !is_true($row{$set}{$_}{received}) } @answered) || !is_false($row{$set}{Silent}{received}) }
            qw(Device Base);
    });
    $judge->('time-within-bounds', [ $clock, @{ $device->(@answered) } ], sub {
        return !grep {
            my @one = $replies->($_);
            my @accepted = @{ $_->{accepted_us} };
            !(@one == 1 && @accepted == 1 && $one[0] + $low <= $_->{time_ns} && $_->{time_ns} <= ($accepted[0] + 1) * 1000 + $high);
        } map { $row{Device}{$_} } @answered;
    });
    $judge->('time-equals-frame', $device->(@TIME_INPUTS), sub { return $equal->(@TIME_INPUTS) });
    $judge->('linked-event-time-equals-frame', $device->('Linked'), sub { return $equal->('Linked') });
    $judge->('output-time-equals-frame', $device->(@TIME_OUTPUTS), sub { return $equal->(@TIME_OUTPUTS) });
    $judge->('linked-output-time-equals-frame', $device->('LinkedText'), sub { return $equal->('LinkedText') });
    $judge->('error-reply-time-equals-frame', $device->('Error'),
             sub { return $row{Device}{Error}{outcome} == 6 && $row{Device}{Error}{native} == 6 && $equal->('Error') });
    # A security report and a rejected response: a native failure of the kind, with a receive time that TIME equals.
    for (['report-reply-time-equals-frame', 'Report', 5], ['rejected-reply-time-equals-frame', 'Rejected', 9]) {
        my ($name, $suffix, $native) = @$_;
        $judge->($name, $device->($suffix),
                 sub { return $row{Device}{$suffix}{outcome} == 6 && $row{Device}{$suffix}{native} == $native && $equal->($suffix) });
    }
    $judge->('group-one-time', [$group], sub {
        my %times = map { $_ => 1 } @{ $group->{times_ns} };
        return @{ $group->{times_ns} } == $TIME_GROUP && keys(%times) == 1 && $replies->($group) == 1;
    });
    $judge->('no-reply-time-is-processing', [ $row{Device}{Silent}, $refused ], sub {
        return $row{Device}{Silent}{native} == 2 && $refused->{severity} == 3 && !grep { !$current->($_) } $row{Device}{Silent}, $refused;
    });
    $judge->('simulated-completion-leaves-no-time', [ $simulated, $after ],
             sub { return is_true($simulated->{received}) && $after->{severity} == 3 && $current->($after) });
    $judge->('tse0-time-is-processing', [ $clock, map { $row{Base}{$_} } @answered, 'Silent' ], sub {
        return !grep { !$current->($_) || @{ $_->{accepted_us} } != 1 || $_->{time_ns} < $_->{accepted_us}[0] * 1000 + $low }
            map { $row{Base}{$_} } @answered, 'Silent';
    });
    $judge->('state-record-time-current', [ @named[0 .. 2] ], sub { return !grep { !$current->($_) } @named });

    # A request that no reply ended: the outcome, no receive time, and the TIME of its processing.
    my $ended = sub {
        my ($event, @outcomes) = @_;
        return (grep { $event->{outcome} == $_ } @outcomes) && is_false($event->{received}) && $current->($event);
    };
    # The request of such a record that the dropping proxy took before the action ended it.
    my $sent = sub {
        my ($event) = @_;
        return grep { $_ >= $event->{started_us} * 1000 && $_ <= ($event->{acted_us} + 1) * 1000 }
            $reported->('record-response-drop', 'fault_request');
    };
    my ($late, $killed, $cut, $stopped) = @ended{qw(Late Killed Cut Stopped)};
    my @delivered = $reported->('record-response-delay', 'fault_delayed_delivery');
    $judge->('late-reply-time-is-processing', [$late], sub {
        return $ended->($late, 2) && $late->{later_ns} == $late->{time_ns} && @delivered == 1 && $delivered[0] > $late->{result_us} * 1000 &&
            $delivered[0] < $late->{later_us} * 1000;
    });
    my $silent = $device->(qw(SilentOut SilentText));
    $judge->('no-reply-output-time-is-processing', $silent,
             sub { return !grep { !is_false($_->{received}) || $_->{native} != 2 || !$current->($_) } @$silent });
    # The one round of each subscription: every record was taken before it processed, and the proxy saw one request.
    my $one = sub { my ($proxy) = @_; return $reported->($proxy, 'fault_request') == 1 };
    my @subscribed = map { $round{$_} } @TIME_SUBSCRIBED;
    $judge->('subscription-time-equals-frame', \@subscribed, sub {
        return $one->('record-response-sub-delay') &&
            !grep { !is_false($_->{early}) || !is_true($_->{received}) || $_->{time_ns} != $_->{received_ns} } @subscribed;
    });
    my $dead = $round{SubDead};
    $judge->('subscription-no-reply-time-is-processing', [$dead], sub {
        return $one->('record-response-sub-drop') && is_false($dead->{early}) && is_false($dead->{received}) &&
            $dead->{outcome} == 6 && $dead->{native} == 2 && $current->($dead);
    });
    $judge->('worker-failure-time-is-processing', [$killed], sub { return $ended->($killed, 3, 4) && $sent->($killed) == 1 });
    $judge->('channel-failure-time-is-processing', [$cut], sub { return $ended->($cut, 3) && $sent->($cut) == 1 });
    $judge->('stop-time-is-processing', [$stopped], sub { return $ended->($stopped, 5) && $sent->($stopped) == 1 });
    return;
}

# The checks of the start of one fixture agent: it is ready, and the one socket that it holds is on its own port and address family.
sub agent_checks {
    my ($checks, $dir, $name) = @_;
    return unless -f "$dir/$name.ready";
    my $ready = read_file("$dir/$name.ready") =~ /^1/ ? 1 : 0;
    push @$checks, ["$name:bind-ready", $ready];
    return unless $ready;
    my $six = $name eq $AGENT6;
    my $state = decode_json(read_file("$dir/$name.sockets.json"));
    my @listeners = @{ $state->{sockets} };
    my $port = (split ' ', read_file("$dir/$name.port"))[0];
    push @$checks, ["$name:only-owned-loopback-listener", @listeners == 1 && $listeners[0]{table} eq ($six ? 'udp6' : 'udp') &&
                    $listeners[0]{local} eq sprintf(($six ? '00000000000000000000000001000000' : '0100007F') . ':%04X', $port)];
    return;
}

sub judge {
    my ($dir, $case) = @_;
    defined $case && -d $dir or die "usage: records.pl judge OUT CASE\n";
    grep { $_ eq $case } @CASES or die "unknown case $case\n";
    my $aborted = -e "$dir/aborted" ? 1 : 0;
    my @checks;
    my @tokens;
    my @started = ($AGENT);
    for my $name (@{ $PROXIES{$case} || [] }) {
        push @started, $name;
        push @started, $AGENT6 if ($SECOND_AGENT{$case} // '') eq $name;
    }
    for my $agent (grep { $_ eq $AGENT || $_ eq $AGENT6 } @started) {
        for my $kind (qw(community auth privacy)) {
            my $path = "$dir/$agent-$kind";
            next unless -f $path;
            my $token = read_file($path);
            $token =~ s/\s+\z//;
            push @tokens, $token if length $token;
        }
    }
    # The agents and the fault proxies of the case, in the order of their start.
    my @proxies = @{ $PROXIES{$case} || [] };
    for my $name (@started) {
        if ($name eq $AGENT || $name eq $AGENT6) {
            agent_checks(\@checks, $dir, $name);
        } elsif (-f "$dir/$name.ready") {
            push @checks, ["$name:ready", read_file("$dir/$name.ready") =~ /^1/ ? 1 : 0];
        }
    }
    # The record test program.
    my @observed;
    my @libraries;
    my @tags = run_tags($case);
    my $judged = eval {
        for my $tag (@tags) {
            -f "$dir/$tag.rc" or die "the record test program did not run\n";
            push @checks, ["$tag:retired-hold", hold_ok($dir, $tag, $case)]
                if $WINDOWS{$case} && (!$HOLD_NORMAL_ONLY{$case} || $tag =~ /^records-normal-/);
            my ($code, $forced) = split ' ', read_file("$dir/$tag.rc");
            push @checks, ["$tag:return", $code == 0 && !$forced];
            my @run = events(read_file("$dir/$tag.stdout"), $case eq 'repeat-detach' ? 'repeat_detach_parse_error' : undef);
            if ($tag =~ /^records-near-(\d+)ms-\d+\z/) {
                $_->{margin_ms} = $1 + 0 for grep { ($_->{event} // '') eq 'near_deadline' } @run;
            }
            annotate_deadline(\@run, $dir, $tag) if $case eq 'deadline-queue';
            if ($case eq 'stop-queued' || $case eq 'rebuild' || $case eq 'rebuild-maximum') {
                my $sets = proxy_sets($dir, $tag, $PROXIES{$case}[0]);
                $_->{proxy_sets} = $sets for grep { ($_->{event} // '') eq 'stop_queued' } @run;
            }
            push @observed, @run;
            deadline_threshold(\@checks, \@observed) if $case eq 'deadline-queue' && $tag eq "records-sample-$DEADLINE_TRIALS";
        }
        deadline_all_relaunches(\@observed) if $case eq 'deadline-queue';
        unless ($SKIP_SHARED{$case}) {
            my ($summary) = grep { ($_->{event} // '') eq 'record_summary' } @observed;
            $summary ||= {};
            push @checks, ['actual-eleven-record-path', is_number($summary->{records}) && $summary->{records} == 11 &&
                           ($summary->{checks} // 0) > 100];
            my @completions = grep { ($_->{event} // '') eq 'record_completed' } @observed;
            my $identities = @completions ? 1 : 0;
            for my $event (@completions) {
                last unless $identities;
                $identities = 0 unless required($event, 'activation') == 1 &&
                    required($event, 'revision') == 1 && required($event, 'handle') > 0;
            }
            push @checks, ['actual-record-identities', $identities];
            my @pressure = grep { ($_->{event} // '') eq 'callback_pressure' } @observed;
            push @checks, ['actual-callback-pressure', scalar(grep { ($_->{enqueue_failures} // 0) > 0 && $_->{completed_once} } @pressure) ? 1 : 0];
            my %records = map { (defined $_->{record} ? $_->{record} : "\0absent") => 1 } @pressure;
            push @checks, ['actual-GET-and-SET-pressure', join(',', sort keys %records) eq 'Records_Ao,Records_Longin'];
        }
        case_checks(\@checks, $case, \@observed, $dir);
        @libraries = libraries("$dir/$tags[-1].stderr");
        push @checks, ['IOC-native-free', @libraries && !grep { index($_, 'netsnmp') >= 0 } @libraries];
        write_file("$dir/record-observations.json", JSON::PP->new->canonical->pretty->encode(\@observed));
        1;
    };
    my $judge_error = $@;
    unless ($judged) {
        $aborted = 1;
        write_file("$dir/abort.json", JSON::PP->new->canonical->pretty->encode({ message => "$judge_error" }));
    }
    # The stop of the proxies, last started first, then of the agent, and the scan of the records.
    for my $name (reverse @started) {
        next unless -f "$dir/$name.stop";
        my ($code, $forced) = split ' ', read_file("$dir/$name.stop");
        push @checks, ["$name:normal-stop", $code == 0 && !$forced];
    }
    my (@leaks, @diagnostics);
    opendir(my $dh, $dir) or die "cannot read $dir: $!\n";
    for my $name (sort readdir $dh) {
        next unless $name =~ /\.(?:stdout|stderr|json)\z/ && $name ne 'results.json';
        my $text = read_file("$dir/$name");
        push @leaks, $name if grep { index($text, $_) >= 0 } @tokens;
        push @diagnostics, $name if $name =~ /\.stderr\z/ &&
            grep { index($text, $_) >= 0 } ('ERROR: AddressSanitizer', 'runtime error:', 'AddressSanitizer:DEADLYSIGNAL');
    }
    closedir($dh);
    push @checks, ['secret-sentinels-absent', !@leaks], ['sanitizer-diagnostics-absent', !@diagnostics];
    my $products = -f "$dir/products.txt" ? read_file("$dir/products.txt") : "$ROOT/bin/linux-x86_64";
    chomp $products;
    my @inputs = (sort(glob("$ROOT/snmp3App/src/*.cpp")), sort(glob("$ROOT/snmp3App/src/*.h")),
        map({ "$ROOT/tests/rewrite/$_" } qw(test_records.bash records.pl RecordTest.cpp NativeAgent.cpp db/records.db db/record-output.db)),
        "$ROOT/dbd/snmp3RecordTest.dbd", map { "$products/$_" } qw(snmp3RecordTest snmp3NativeProbe snmp3Worker snmp3NativeAgent));
    push @inputs, map { "$ROOT/tests/rewrite/db/$_" } qw(record-edges.db record-order.db) if $case eq 'edges';
    push @inputs, "$ROOT/tests/rewrite/db/record-queue.db", "$ROOT/tests/rewrite/helpers/udp_fault.py"
        if $case eq 'near-deadline' || $case eq 'deadline-queue' || $case eq 'stop-queued' || $case eq 'rebuild';
    push @inputs, "$ROOT/tests/rewrite/db/record-rebuild.db", "$ROOT/tests/rewrite/helpers/udp_fault.py" if $case eq 'rebuild-maximum';
    push @inputs, "$ROOT/tests/rewrite/db/record-active.db", "$ROOT/tests/rewrite/db/record-queued-simm.db",
        "$ROOT/tests/rewrite/helpers/udp_fault.py" if $case eq 'queued-simm';
    push @inputs, "$ROOT/tests/rewrite/db/record-active.db", "$ROOT/tests/rewrite/db/record-delayed-simm.db",
        "$ROOT/tests/rewrite/helpers/udp_fault.py" if $case eq 'delayed-simm';
    push @inputs, "$ROOT/tests/rewrite/db/record-retirement.db", "$ROOT/tests/rewrite/helpers/udp_fault.py" if $case eq 'retirement-flow';
    push @inputs, "$ROOT/tests/rewrite/db/record-alarms.db", "$ROOT/tests/rewrite/helpers/udp_fault.py" if $case eq 'alarms';
    push @inputs, "$dir/record-wake.db", "$ROOT/tests/rewrite/helpers/udp_fault.py" if $case eq 'wake-loop';
    push @inputs, "$ROOT/tests/rewrite/db/record-time.db", "$ROOT/tests/rewrite/db/record-time-subscription.db", "$dir/record-time.cmd",
        "$ROOT/tests/rewrite/helpers/udp_fault.py" if $case eq 'reply-time';
    push @inputs, "$ROOT/tests/rewrite/db/record-policy.db", "$ROOT/tests/rewrite/helpers/udp_fault.py" if $case eq 'policy';
    push @inputs, "$ROOT/tests/rewrite/db/record-stop.db", "$ROOT/tests/rewrite/helpers/udp_fault.py"
        if $case eq 'stop-inflight' || $case eq 'stop-downstream' || $case eq 'stop-enqueue-failed' || $case eq 'live-detach' ||
            $case eq 'repeat-detach';
    push @inputs, map { "$ROOT/tests/rewrite/helpers/$_" } qw(retired_hold.py runtime_thread_limit.py) if $WINDOWS{$case};
    my $failed = grep { !$_->[1] } @checks;
    my $passed = !$failed && !$aborted && @checks ? 1 : 0;
    my %result = (passed => $passed ? JSON::PP::true : JSON::PP::false, aborted => $aborted ? JSON::PP::true : JSON::PP::false,
        checks => [map { { name => $_->[0], passed => $_->[1] ? JSON::PP::true : JSON::PP::false, @$_ > 2 ? (actual => $_->[2]) : () } } @checks],
        inputs => digests(@inputs), loaded_libraries => digests(@libraries, map { libraries("$dir/$_.stderr") } @tags, @proxies, grep { $_ eq $AGENT || $_ eq $AGENT6 } @started),
        scope => "Record case $case; qualifies this invocation only and does not close the full T1-T14 matrix");
    write_file("$dir/results.json", JSON::PP->new->canonical->pretty->encode(\%result));
    printf "%s %s\n", $_->[1] ? 'PASS' : 'FAIL', $_->[0] for @checks;
    printf "%s: %s/results.json\n", $passed ? 'PASS' : 'FAIL', $dir;
    return $passed ? 0 : 1;
}

sub main {
    my ($command, @arguments) = @_;
    defined $command or die "usage: records.pl port|sockets|config|faultport|budgets|judge ...\n";
    return free_port(@arguments) if $command eq 'port';
    return sockets(@arguments) if $command eq 'sockets';
    return config(@arguments) if $command eq 'config';
    return fault_port(@arguments) if $command eq 'faultport';
    return budgets(@arguments) if $command eq 'budgets';
    return judge(@arguments) if $command eq 'judge';
    die "unknown command $command\n";
}

my $status = eval { main(@ARGV) };
if (!defined $status) {
    print STDERR "records.pl: $@";
    exit 2;
}
exit $status;
