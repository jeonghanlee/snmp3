#!/usr/bin/env perl
# Runs one measurement of an IOC against two units through one UDP relay per unit, each relay on its own listen
# address. Starts the relays, the IOC and a camonitor -tsc of the input records, waits until the freshness record of
# each unit has a line, and then either checks for a short time that both advance without alarm (--check-only) or
# observes one phase A of a fixed length that ends by itself. Writes inputs.json (the SHA-256 of the files of the
# run), events.log, camonitor.log, ioc.log, the relay logs and run.json. With --legacy-credentials it creates the
# credential file of the legacy module for the run and removes it when the IOC log shows iocInit. No address of a
# unit and no credential value is printed or logged.
use strict;
use warnings;
use Cwd qw(abs_path getcwd);
use Fcntl qw(O_WRONLY O_CREAT O_EXCL);
use File::Basename qw(basename dirname);
use File::Find ();
use File::Path qw(make_path remove_tree);
use File::Spec;
use File::Temp qw(tempdir);
use Getopt::Long qw(GetOptionsFromArray);
use IO::Handle;
use JSON::PP;
use POSIX qw(:sys_wait_h);
use Pod::Usage;
use Time::HiRes qw(time);

my $EXIT_FAILED = 1;
my $EXIT_USAGE = 2;
my $EXIT_STOPPED = 3;
my $EXIT_INCOMPLETE = 4;
my $EXIT_CREDENTIAL_LEFT = 5;
my $EXEC_FAILURE = 127;
my @UNITS = qw(PDU1 PDU2);
my %LISTEN = (PDU1 => '127.0.0.1:16101', PDU2 => '127.0.0.2:16106');
my $UNIT_PORT = 161;
my $CREDENTIAL_NAME = 'ver3.txt';
my $CREDENTIAL_VARIABLE = 'SNMP_PROFILE_DIR';
my $HASH_COMMAND = 'sha256sum';
my $LIBRARY_WORD = 'snmp';
my $POLL_SECONDS = 0.5;
my $RELAY_START_SECONDS = 0.5;
my $STOP_SECONDS = 10;
my $P95 = 0.95;
my $TIME = qr/\d{4}-\d\d-\d\d \d\d:\d\d:\d\d(?:\.\d+)?/;
my $LINE = qr/^(\S+)\s+(<undefined>|$TIME)\s*\(($TIME)\)\s+(\S+)(.*)$/;

my (%child, $interrupted, $credential_directory, $credential_left);

sub slurp {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    local $/;
    my $text = <$in>;
    close($in) or die "cannot close $path: $!\n";
    return $text;
}

# The text of a file that a child writes; empty while the child has not created it yet.
sub slurp_present {
    my ($path) = @_;
    return -e $path ? slurp($path) : '';
}

sub spill {
    my ($path, $text) = @_;
    open(my $out, '>:raw', $path) or die "cannot write $path: $!\n";
    print {$out} $text or die "cannot write $path: $!\n";
    close($out) or die "cannot close $path: $!\n";
    return;
}

sub exec_or_exit {
    my (@command) = @_;
    {
        no warnings 'exec';
        exec { $command[0] } @command;
    }
    POSIX::_exit($EXEC_FAILURE);
}

sub run_capture {
    my (@command) = @_;
    my $pid = open(my $out, '-|');
    defined $pid or die "$command[0]: fork: $!\n";
    exec_or_exit(@command) if !$pid;
    my $text = do { local $/; <$out> };
    close($out);
    die "$command[0]: terminated by signal " . ($? & 127) . "\n" if $? & 127;
    return ($? >> 8, defined $text ? $text : '');
}

sub sha256_file {
    my ($path) = @_;
    if (eval { require Digest::SHA; 1 }) {
        my $sha = Digest::SHA->new(256);
        $sha->addfile($path, 'b');
        return $sha->hexdigest;
    }
    my ($status, $text) = run_capture($HASH_COMMAND, '--', $path);
    die "$HASH_COMMAND: exit $status\n" if $status;
    my ($hex) = $text =~ /^\\?([0-9a-f]{64})\s/ or die "$HASH_COMMAND: bad output\n";
    return $hex;
}

# Starts a child with the given standard streams and returns its process ID. A stream is a path to write, or an
# open handle; the standard input is /dev/null unless a handle is given.
sub start_child {
    my ($name, $command, %setup) = @_;
    my $pid = fork();
    defined $pid or die "$name: fork: $!\n";
    if (!$pid) {
        my $ready = eval {
            $SIG{INT} = 'DEFAULT';
            $SIG{TERM} = 'DEFAULT';
            if ($setup{directory}) { chdir($setup{directory}) or die "chdir: $!\n"; }
            %ENV = %{ $setup{environment} } if $setup{environment};
            if ($setup{input}) { open(STDIN, '<&', $setup{input}) or die "stdin: $!\n"; }
            else               { open(STDIN, '<', '/dev/null') or die "stdin: $!\n"; }
            open(STDOUT, '>', $setup{output}) or die "stdout: $!\n";
            if ($setup{errors_to_output}) { open(STDERR, '>&', \*STDOUT) or die "stderr: $!\n"; }
            else                          { open(STDERR, '>', '/dev/null') or die "stderr: $!\n"; }
            1;
        };
        POSIX::_exit($EXEC_FAILURE) unless $ready;
        exec_or_exit(@$command);
    }
    $child{$name} = $pid;
    return $pid;
}

# True while the child runs; a child that ended is reaped and forgotten.
sub running {
    my ($name) = @_;
    my $pid = $child{$name} or return 0;
    my $waited = waitpid($pid, WNOHANG);
    return 1 if $waited == 0;
    delete $child{$name};
    return 0;
}

sub stop_children {
    my (@names) = @_;
    for my $name (@names) {
        kill('TERM', $child{$name}) if running($name);
    }
    my $deadline = time() + $STOP_SECONDS;
    for my $name (@names) {
        while (running($name) && time() < $deadline) { select(undef, undef, undef, 0.1); }
        next unless running($name);
        kill('KILL', $child{$name});
        waitpid($child{$name}, 0);
        delete $child{$name};
    }
    return;
}

sub utc_text {
    my ($epoch) = @_;
    my ($seconds, $fraction) = split /\./, sprintf('%.6f', $epoch);
    return POSIX::strftime('%Y-%m-%dT%H:%M:%S', gmtime($seconds)) . ".${fraction}Z";
}

sub local_text {
    my ($epoch) = @_;
    my ($seconds, $fraction) = split /\./, sprintf('%.6f', $epoch);
    return POSIX::strftime('%Y-%m-%d %H:%M:%S', localtime($seconds)) . ".$fraction";
}

sub local_epoch {
    my ($text) = @_;
    my ($year, $month, $day, $hour, $minute, $second, $fraction) =
        $text =~ /^(\d{4})-(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d)(\.\d+)?$/ or die "not a time: $text\n";
    return POSIX::mktime($second, $minute, $hour, $day, $month - 1, $year - 1900, 0, 0, -1)
        + (defined $fraction ? "0$fraction" : 0);
}

sub round3 {
    my ($value) = @_;
    return sprintf('%.3f', $value) + 0;
}

sub read_targets {
    my ($path) = @_;
    my $decoded = JSON::PP->new->decode(slurp($path));
    die "$path: expected an object with targets\n" unless ref($decoded) eq 'HASH' && ref($decoded->{targets}) eq 'ARRAY';
    my %target;
    for my $entry (@{ $decoded->{targets} }) {
        die "$path: expected target objects with a label\n" unless ref($entry) eq 'HASH' && defined $entry->{label};
        $target{ $entry->{label} } = $entry;
    }
    for my $unit (@UNITS) {
        die "$path: no target $unit with an address\n" unless $target{$unit} && defined $target{$unit}{address};
    }
    return %target;
}

# The files whose SHA-256 a run records: this program, the relay and interval programs, the targets file, the
# files among the words of the IOC command, the absolute paths a startup script among them names in quotes, the
# shared libraries of the IOC executable whose name holds "snmp", and the files below each --hash-path.
sub input_files {
    my ($option) = @_;
    my %found = map { abs_path($_) => 1 } $0, $option->{relay}, $option->{interval}, $option->{targets};
    my $binary;
    for my $word (@{ $option->{command} }) {
        my $path = File::Spec->file_name_is_absolute($word) ? $word : File::Spec->catfile($option->{'ioc-cwd'}, $word);
        next unless -f $path;
        $found{ abs_path($path) } = 1;
        $binary //= abs_path($path);
        next unless basename($path) =~ /^st/;
        for my $name (slurp($path) =~ /"(\/[^"]+)"/g) {
            $found{ abs_path($name) } = 1 if -f $name;
        }
    }
    if (defined $binary) {
        my ($status, $listing) = run_capture('ldd', $binary);
        for my $line (split /\n/, $listing) {
            my ($library) = $line =~ /=> (\/\S+)/ or next;
            $found{ abs_path($library) } = 1 if basename($library) =~ /\Q$LIBRARY_WORD\E/i && -f $library;
        }
    }
    for my $extra (@{ $option->{hash_paths} }) {
        if (-d $extra) {
            File::Find::find({ no_chdir => 1, wanted => sub {
                if (-d $_ && basename($_) eq '.git') { $File::Find::prune = 1; return; }
                $found{ abs_path($_) } = 1 if -f $_;
            } }, $extra);
        }
        elsif (-f $extra) { $found{ abs_path($extra) } = 1; }
        else              { die "--hash-path does not exist: $extra\n"; }
    }
    return sort { $a cmp $b } keys %found;
}

# Rows of one record in the camonitor log: client time, numeric value or undef, and whether the line is in alarm.
sub record_rows {
    my ($log, $record) = @_;
    my @rows;
    for my $line (split /\n/, slurp($log)) {
        my ($name, $server, $client, $value, $rest) = $line =~ $LINE or next;
        next unless $name eq $record;
        push @rows, [ local_epoch($client), $value =~ /^-?\d+(?:\.\d+)?$/ ? $value + 0 : undef,
            $rest =~ /INVALID|UDF/ ? 1 : 0 ];
    }
    return @rows;
}

sub relay_rows {
    my ($path) = @_;
    my @rows;
    return @rows unless -e $path;
    for my $line (split /\n/, slurp($path)) {
        my $row = eval { JSON::PP->new->decode($line) };
        push @rows, $row if ref($row) eq 'HASH' && defined $row->{dir} && defined $row->{wall};
    }
    return @rows;
}

# Requests of a relay log inside the window, their replies, and the p50, p95 and maximum of the reply times.
sub relay_statistics {
    my ($path, $start, $end) = @_;
    my (%request, %reply);
    for my $row (relay_rows($path)) {
        my $key = $row->{msgid} // 'none';
        if ($row->{dir} eq 'request') { $request{$key} = $row; }
        else                          { $reply{$key} = $row; }
    }
    my @inside = grep { $request{$_}{wall} >= $start && $request{$_}{wall} <= $end } keys %request;
    my @paired = sort { $a <=> $b } map { $reply{$_}{latency_ms} } grep { $reply{$_} && defined $reply{$_}{latency_ms} } @inside;
    my %result = (requests => scalar(@inside), paired => scalar(@paired), unanswered => @inside - @paired,
        p50_ms => undef, p95_ms => undef, max_ms => undef);
    if (@paired) {
        my $middle = int(@paired / 2);
        $result{p50_ms} = round3(@paired % 2 ? $paired[$middle] : ($paired[ $middle - 1 ] + $paired[$middle]) / 2);
        my $index = int($P95 * @paired);
        $index = $#paired if $index > $#paired;
        $result{p95_ms} = round3($paired[$index]);
        $result{max_ms} = round3($paired[-1]);
    }
    return \%result;
}

sub replies_between {
    my ($path, $start, $end) = @_;
    return scalar grep { $_->{dir} eq 'reply' && $_->{wall} > $start && $_->{wall} <= $end } relay_rows($path);
}

# Creates the credential file of the legacy module from the PDU1 entry of the targets; both entries must hold the
# same user, algorithms and secret contents. Returns the new directory.
sub make_credentials {
    my ($target, $base) = @_;
    my ($first, $second) = @{$target}{@UNITS};
    my $read = sub { my $bytes = slurp($_[0]); $bytes =~ s/[\r\n]+\z//; return $bytes; };
    my ($auth, $priv) = ($read->($first->{authSecretFile}), $read->($first->{privSecretFile}));
    my $same = !grep { ($first->{$_} // '') ne ($second->{$_} // '') } qw(user authAlgorithm privAlgorithm);
    $same &&= $auth eq $read->($second->{authSecretFile}) && $priv eq $read->($second->{privSecretFile});
    die "the legacy module takes one credential set for both units, but the two entries differ\n" unless $same;
    my $directory = tempdir('ver3-XXXXXX', DIR => $base);
    sysopen(my $out, File::Spec->catfile($directory, $CREDENTIAL_NAME), O_WRONLY | O_CREAT | O_EXCL, 0600)
        or die "cannot create the credential file: $!\n";
    binmode($out) or die "cannot create the credential file: $!\n";
    print {$out} "SecurityName $first->{user}\nAuthType $first->{authAlgorithm}\nPrivType $first->{privAlgorithm}\n"
        . "AuthPassphrase $auth\nPrivPassphrase $priv\nSecurityLevel authPriv\n"
        or die "cannot write the credential file: $!\n";
    close($out) or die "cannot close the credential file: $!\n";
    return $directory;
}

sub main {
    my (@argv) = @_;
    my %option = ('credential-base' => '/dev/shm', 'ca-addr' => '127.0.0.1:19101', camonitor => 'camonitor',
        relay => File::Spec->catfile(dirname(abs_path($0)), 'udp_relay.pl'),
        interval => File::Spec->catfile(dirname(abs_path($0)), 'interval_stats.pl'),
        seconds => 300, 'check-seconds' => 20, 'settle-seconds' => 60);
    my (@records, @listens, @environment, @hash_paths);
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'run-dir=s', 'label=s', 'targets=s', 'record=s' => \@records,
        'listen=s' => \@listens, 'inputs=s', 'ioc-cmd=s', 'ioc-cwd=s', 'ioc-env=s' => \@environment,
        'legacy-credentials', 'credential-base=s', 'hash-path=s' => \@hash_paths, 'ca-addr=s', 'camonitor=s',
        'relay=s', 'interval=s', 'seconds=f', 'check-only', 'check-seconds=f', 'settle-seconds=f', 'help');
    if (!$parsed || @argv) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    if ($option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1);
        return 0;
    }
    for my $required (qw(run-dir label targets inputs ioc-cmd ioc-cwd)) {
        next if defined $option{$required};
        print STDERR "measure_run.pl: --$required is required\n";
        return $EXIT_USAGE;
    }
    my (%record, %listen);
    for my $item (@records) {
        my ($unit, $name) = $item =~ /^(\w+)=(\S+)$/ or die "--record expects UNIT=RECORD: $item\n";
        $record{$unit} = $name;
    }
    %listen = %LISTEN;
    for my $item (@listens) {
        my ($unit, $address) = $item =~ /^(\w+)=([0-9.]+:\d+)$/ or die "--listen expects UNIT=ADDRESS:PORT: $item\n";
        $listen{$unit} = $address;
    }
    for my $unit (@UNITS) {
        die "--record $unit=RECORD is required\n" unless defined $record{$unit};
    }
    $option{command} = [ split ' ', $option{'ioc-cmd'} ];
    $option{hash_paths} = \@hash_paths;
    die "--ioc-cmd is empty\n" unless @{ $option{command} };
    my %ioc_environment = %ENV;
    for my $item (@environment) {
        my ($key, $value) = $item =~ /^([^=]+)=(.*)$/s or die "--ioc-env expects KEY=VALUE: $item\n";
        $ioc_environment{$key} = $value;
    }
    my %target = read_targets($option{targets});
    my %seen;
    my @names = grep { /\S/ && !$seen{$_}++ } (split(/\r?\n/, slurp($option{inputs})), @record{@UNITS});
    s/^\s+|\s+$//g for @names;

    my $directory = $option{'run-dir'};
    if (-e $directory) {
        opendir(my $handle, $directory) or die "cannot read $directory: $!\n";
        my @entries = grep { !/^\.\.?$/ } readdir($handle);
        closedir($handle);
        die "run directory exists and is not empty\n" if @entries;
    }
    make_path($directory);
    $directory = abs_path($directory);
    my $path = sub { return File::Spec->catfile($directory, @_) };
    open(my $events, '>>', $path->('events.log')) or die "cannot write events.log: $!\n";
    $events->autoflush(1);
    my $log = sub { print {$events} utc_text(time()), " $_[0]\n" or die "cannot write events.log: $!\n"; return; };

    my ($stopped_by, @phases, $check);
    local $SIG{INT} = sub { $interrupted = 1 };
    local $SIG{TERM} = sub { $interrupted = 1 };
    my $remove_credentials = sub {
        my ($reason, $final) = @_;
        return unless defined $credential_directory;
        # Best effort: the file may already be gone, and the IOC writes its own files into this directory.
        unlink File::Spec->catfile($credential_directory, $CREDENTIAL_NAME);
        remove_tree($credential_directory, { error => \my $errors });
        if (-e $credential_directory) {
            $log->("credential file not removed ($reason)");
            if ($final) {
                $credential_left = $credential_directory;
                $credential_directory = undef;
                print "WARNING: the credential file could not be removed; remove this directory by hand: $credential_left\n";
            }
            return;
        }
        $credential_directory = undef;
        $log->("credential file removed ($reason)");
        return;
    };
    # Waits; returns false when the run must stop, with the reason in $stopped_by.
    my $wait = sub {
        my ($seconds, $until) = @_;
        my $end = time() + $seconds;
        while (time() < $end) {
            $remove_credentials->('iocInit')
                if defined $credential_directory && slurp_present($path->('ioc.log')) =~ /iocInit/;
            return 1 if $until && $until->();
            if ($interrupted) { $stopped_by //= 'interrupted'; return 0; }
            if (!running('ioc')) { $stopped_by //= 'the IOC ended'; return 0; }
            select(undef, undef, undef, $POLL_SECONDS);
        }
        return $until ? 0 : 1;
    };

    my $completed = eval {
        my $cwd = getcwd() . '/';
        my %files = map { (index($_, $cwd) == 0 ? substr($_, length $cwd) : $_) => sha256_file($_) } input_files(\%option);
        spill($path->('inputs.json'), JSON::PP->new->canonical->pretty->encode({ perl => sprintf('%vd', $^V), files => \%files }));
        $log->('inputs.json written (' . scalar(keys %files) . ' files)');

        for my $unit (@UNITS) {
            start_child("relay-$unit", [ $^X, $option{relay}, '--listen', $listen{$unit}, '--peer',
                "$target{$unit}{address}:" . ($target{$unit}{port} // $UNIT_PORT), '--log', $path->("relay-$unit.jsonl"),
                '--label', $unit ], output => $path->("relay-$unit.summary.json"));
        }
        select(undef, undef, undef, $RELAY_START_SECONDS);
        die "a relay did not start\n" if grep { !running("relay-$_") } @UNITS;
        $log->('relays started');

        if ($option{'legacy-credentials'}) {
            $credential_directory = make_credentials(\%target, $option{'credential-base'});
            $ioc_environment{$CREDENTIAL_VARIABLE} = $credential_directory;
            $log->('credential file created');
        }
        # The IOC shell ends at the end of its standard input, so the write end stays open for the run.
        pipe(my $ioc_input, my $ioc_hold) or die "pipe: $!\n";
        start_child('ioc', $option{command}, directory => $option{'ioc-cwd'}, environment => \%ioc_environment,
            input => $ioc_input, output => $path->('ioc.log'), errors_to_output => 1);
        close($ioc_input);
        $log->('ioc started');
        my %monitor_environment = (%ENV, EPICS_CA_ADDR_LIST => $option{'ca-addr'}, EPICS_CA_AUTO_ADDR_LIST => 'NO');
        start_child('camonitor', [ $option{camonitor}, '-tsc', @names ], environment => \%monitor_environment,
            output => $path->('camonitor.log'), errors_to_output => 1);

        my $connected = sub {
            my $text = slurp_present($path->('camonitor.log'));
            return !grep { my $name = $_; !grep { /$LINE/ && $1 eq $name } split /\n/, $text } @record{@UNITS};
        };
        if ($wait->($option{'settle-seconds'}, $connected)) {
            $remove_credentials->('connected');
            $log->('records connected');
            if ($option{'check-only'}) {
                my $start = time();
                if ($wait->($option{'check-seconds'})) {
                    for my $unit (@UNITS) {
                        my @all = record_rows($path->('camonitor.log'), $record{$unit});
                        my @rows = grep { $_->[0] >= $start } @all;
                        my @valid = map { $_->[1] } grep { defined $_->[1] && !$_->[2] } @rows;
                        my $invalid = grep { $_->[2] } @rows;
                        my $advancing = @valid >= 2 && $valid[-1] > $valid[0]
                            && !grep { $valid[$_] < $valid[ $_ - 1 ] } 1 .. $#valid;
                        my $alarm_now = @all && $all[-1][2];
                        $check->{$unit} = { values => scalar(@valid), invalid_events => $invalid + 0,
                            alarm_now => $alarm_now ? JSON::PP::true : JSON::PP::false,
                            advancing => $advancing ? JSON::PP::true : JSON::PP::false,
                            ok => $advancing && !$invalid && !$alarm_now ? JSON::PP::true : JSON::PP::false };
                    }
                }
            }
            else {
                my $start = time();
                $log->("phase A: both units connected for $option{seconds} s");
                my $whole = $wait->($option{seconds});
                my $end = time();
                push @phases, { name => 'A', unit => undef, start_wall => $start, end_wall => $end,
                    seconds => round3($end - $start), ($whole ? () : (ended_early => $stopped_by)) };
            }
        }
        else {
            $stopped_by //= "freshness records did not connect within $option{'settle-seconds'} s";
        }
        close($ioc_hold);
        1;
    };
    my $failure = $completed ? undef : $@;
    $stopped_by //= 'tool error' if defined $failure;

    # A second signal must not cut the stop and the result short.
    local $SIG{INT} = 'IGNORE';
    local $SIG{TERM} = 'IGNORE';
    $remove_credentials->('stop', 1);
    stop_children('ioc', 'camonitor');
    stop_children(map { "relay-$_" } @UNITS);
    $log->('all processes stopped');

    my @reasons;
    for my $phase (@phases) {
        my ($start, $end) = @{$phase}{qw(start_wall end_wall)};
        my $camonitor = slurp($path->('camonitor.log'));
        for my $unit (@UNITS) {
            $phase->{relay}{$unit} = relay_statistics($path->("relay-$unit.jsonl"), $start, $end);
            my $input = $path->("interval-$unit.in");
            spill($input, join('', map { "$_\n" } grep { index($_, "$record{$unit} ") == 0 } split /\n/, $camonitor));
            my ($status, $text) = run_capture($^X, $option{interval}, '--start', local_text($start), '--end',
                local_text($end), $input);
            my $report = eval { JSON::PP->new->decode($text) };
            $phase->{interval}{$unit} = $status == 0 && ref($report) eq 'HASH' ? $report : { error => "exit $status" };
        }
        my %replies = map { $_ => replies_between($path->("relay-$_.jsonl"), $start, $end) } @UNITS;
        my @silent = grep { !$replies{$_} } @UNITS;
        my $reason = $phase->{ended_early} ? "phase ended early: $phase->{ended_early}"
            : @silent ? 'no reply from ' . join(', ', @silent) : undef;
        $phase->{check} = { valid => defined $reason ? JSON::PP::false : JSON::PP::true, reason => $reason,
            replies => \%replies };
        push @reasons, "phase $phase->{name}: $reason" if defined $reason;
    }
    push @reasons, 'phase A did not run' if !$option{'check-only'} && !@phases;
    my $complete = $option{'check-only'} ? undef
        : !defined $stopped_by && !@reasons ? JSON::PP::true : JSON::PP::false;
    my %result = (label => "$option{label}", mode => $option{'check-only'} ? 'check' : 'run',
        settings => { seconds => $option{seconds} + 0, check_seconds => $option{'check-seconds'} + 0,
            settle_seconds => $option{'settle-seconds'} + 0 },
        stopped_by => $stopped_by, phases => \@phases, check => $check, complete => $complete,
        incomplete_reasons => \@reasons, credential_file_left => $credential_left);
    spill($path->('run.json'), JSON::PP->new->canonical->pretty->encode(\%result));
    print JSON::PP->new->canonical->encode({ label => $result{label}, stopped_by => $stopped_by, complete => $complete,
        incomplete_reasons => \@reasons, check => $check, credential_file_left => $credential_left,
        phases => [ map { [ $_->{name}, $_->{seconds}, $_->{check}{valid} ] } @phases ] }), "\n";
    print STDERR "measure_run.pl: $failure" if defined $failure;

    return $EXIT_CREDENTIAL_LEFT if defined $credential_left;
    return $EXIT_STOPPED if defined $stopped_by;
    return ($check && !grep { !$check->{$_}{ok} } @UNITS) ? 0 : $EXIT_FAILED if $option{'check-only'};
    return $complete ? 0 : $EXIT_INCOMPLETE;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "measure_run.pl: $error";
    $status = $EXIT_FAILED;
};
exit $status;

__END__

=head1 NAME

measure_run.pl - one measurement run of an IOC against two units through relays

=head1 SYNOPSIS

measure_run.pl --run-dir DIRECTORY --label NAME --targets FILE --record PDU1=RECORD --record PDU2=RECORD
--inputs FILE --ioc-cmd COMMAND --ioc-cwd DIRECTORY [--ioc-env KEY=VALUE]... [--listen UNIT=ADDRESS:PORT]...
[--legacy-credentials] [--credential-base DIRECTORY] [--hash-path PATH]... [--seconds N]
[--check-only] [--check-seconds N] [--settle-seconds N] [--ca-addr ADDRESS:PORT] [--camonitor PATH]
[--relay PATH] [--interval PATH]

=head1 OPTIONS

=over 4

=item --run-dir DIRECTORY

Receives the files of the run; it must be absent or empty.

=item --label NAME

The name of the run in C<run.json>.

=item --targets FILE

A JSON object whose C<targets> list holds, for the labels C<PDU1> and C<PDU2>, the C<address> and optional C<port>
of the unit and, for C<--legacy-credentials>, C<user>, C<authAlgorithm>, C<privAlgorithm>, C<authSecretFile> and
C<privSecretFile>.

=item --record UNIT=RECORD

The freshness record of each unit, whose value advances with time.

=item --inputs FILE

The names of the input records to monitor, one per line; the freshness records are added when absent.

=item --ioc-cmd COMMAND, --ioc-cwd DIRECTORY, --ioc-env KEY=VALUE

The command of the IOC, split at white space, the directory it starts in, and additions to its environment.

=item --listen UNIT=ADDRESS:PORT

The listen address of the relay of a unit; C<PDU1=127.0.0.1:16101> and C<PDU2=127.0.0.2:16106> when not given.

=item --legacy-credentials, --credential-base DIRECTORY

Creates C<ver3.txt> of the legacy module in a new directory of mode 700 below the base (C</dev/shm>), passes the
directory to the IOC as C<SNMP_PROFILE_DIR>, and removes it when the IOC log shows C<iocInit>, when the records are
connected, or when the run stops.

=item --hash-path PATH

A file or a directory tree whose files are added to C<inputs.json>.

=item --seconds N

The length of phase A, 300 when not given.

=item --check-only, --check-seconds N

Runs no phase: watches the freshness records for N seconds (20) and reports for each unit the number of values,
the alarm lines, whether the last line is in alarm and whether the values advance.

=item --settle-seconds N

The time allowed for the first line of both freshness records, 60 when not given.

=item --ca-addr ADDRESS:PORT, --camonitor PATH

The Channel Access address list of C<camonitor> (C<127.0.0.1:19101>) and its executable (C<camonitor> of C<PATH>).

=item --relay PATH, --interval PATH

The relay program and the interval program, C<udp_relay.pl> and C<interval_stats.pl> in the directory of this
program when not given.

=back

=head1 FILES

C<inputs.json>, C<events.log>, C<ioc.log>, C<camonitor.log> (every monitored record), C<relay-UNIT.jsonl>,
C<relay-UNIT.summary.json>, C<interval-UNIT.in> and C<run.json>. C<run.json> holds C<stopped_by>, C<complete>,
C<check> and, for a run, the phase C<A> with C<start_wall>, C<end_wall>, the relay statistics, the interval report
of C<interval_stats.pl> and its validity: both units answered within the phase and the phase ran its whole length.

=head1 EXIT STATUS

0 for a complete run or a check that passed; 1 for a check that failed or an input that was rejected: a malformed
value of C<--record>, C<--listen> or C<--ioc-env>, a missing C<--record>, an unreadable or malformed file, or a run
directory that is not empty; 2 for an unknown option or a missing one of the other required options; 3 when the
run was stopped; 4 for a run that is not complete; 5 when the credential directory could not be removed.

=cut
