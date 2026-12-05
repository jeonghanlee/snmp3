#!/usr/bin/env perl
# Times the SET of one outlet of a unit through an IOC record, from the Channel Access put to the changed state of
# the device. An observer (outlet_watch) reads one object of the outlet over its own SNMPv3 session while this tool
# puts the value of off and the value of on to the command record of the IOC under test, once per transition, and
# restores the original state at the end whatever happened. The values put and the values the observer reads are
# separate pairs, because the state object of an outlet reads on and off with other codes than the command takes.
# Without options it times outlet 8 of PDU1 through its command object. Prints and logs only times, state codes and
# alarm names.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use IO::Select;
use JSON::PP;
use POSIX ();
use Pod::Usage;
use Time::HiRes qw(time);

my $EXIT_DONE = 0;
my $EXIT_FAULT = 1;
my $EXIT_USAGE = 2;
my $EXIT_REFUSED = 5;
my $EXIT_NO_STATE = 6;
my $EXIT_NOT_DONE = 7;
my $EXEC_FAILURE = 127;
my $DEFAULT_ON = 1;
my $DEFAULT_OFF = 2;
my $DEFAULT_UNIT = 'PDU1';
my $DEFAULT_OBJECT = '1.3.6.1.4.1.318.1.1.26.9.2.4.1.5.8';
my $UNIT_PORT = 161;
my $DEFAULT_PATTERN = '^ALSUCL:PDU1:OutletCmd8_$';
my $WATCH_TIMEOUT_MS = 3000;
my $WATCH_SECONDS = 600;
my $FIRST_STATE_SECONDS = 10;
my $POLL_SECONDS = 0.01;
my $SETTLE_SECONDS = 1;
my $MAX_REPEAT = 5;

sub slurp {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    local $/;
    my $text = <$in>;
    close($in) or die "cannot close $path: $!\n";
    return $text;
}

sub exec_or_exit {
    my (@command) = @_;
    {
        no warnings 'exec';
        exec { $command[0] } @command;
    }
    POSIX::_exit($EXEC_FAILURE);
}

# Runs a command without a shell and returns its standard output; its standard error is discarded.
sub run_capture {
    my (@command) = @_;
    my $pid = open(my $out, '-|');
    defined $pid or die "$command[0]: fork: $!\n";
    if (!$pid) {
        open(STDERR, '>', '/dev/null') or POSIX::_exit($EXEC_FAILURE);
        exec_or_exit(@command);
    }
    my $text = do { local $/; <$out> };
    close($out);
    return defined $text ? $text : '';
}

# The path of a Channel Access tool: in the given directory, or else the first executable of that name in PATH.
sub ca_tool {
    my ($directory, $name) = @_;
    if (defined $directory) {
        my $path = "$directory/$name";
        die "$path is not executable\n" unless -f $path && -x $path;
        return $path;
    }
    for my $entry (split /:/, $ENV{PATH} // '') {
        my $path = (length $entry ? $entry : '.') . "/$name";
        return $path if -f $path && -x $path;
    }
    die "$name not found in PATH; give --ca-bin\n";
}

sub now_ms { return time() * 1000 }

sub round_to {
    my ($value, $places) = @_;
    return sprintf("%.${places}f", $value) + 0;
}

# True when the flag file holds {"write": true}; a missing or malformed file counts as no permission.
sub write_allowed {
    my ($path) = @_;
    my $flag = eval { JSON::PP->new->decode(slurp($path)) };
    return ref($flag) eq 'HASH' && JSON::PP::is_bool($flag->{write}) && $flag->{write} ? 1 : 0;
}

sub main {
    my (@argv) = @_;
    my %option = (repeat => 1, 'ca-addr' => '127.0.0.1:19101', 'timeout-seconds' => 30, unit => $DEFAULT_UNIT,
        'put-on' => $DEFAULT_ON, 'put-off' => $DEFAULT_OFF, 'read-on' => $DEFAULT_ON, 'read-off' => $DEFAULT_OFF);
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'record=s', 'repeat=i', 'ca-addr=s', 'timeout-seconds=f',
        'log=s', 'targets=s', 'flag-file=s', 'watch-bin=s', 'record-pattern=s', 'peer=s', 'user=s', 'auth-file=s',
        'priv-file=s', 'ca-bin=s', 'unit=s', 'object=s', 'put-on=i', 'put-off=i', 'read-on=i', 'read-off=i', 'help');
    if (!$parsed || @argv) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    if ($option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1);
        return 0;
    }
    for my $required (qw(record log flag-file watch-bin)) {
        next if defined $option{$required};
        print STDERR "outlet_set_time.pl: --$required is required\n";
        return $EXIT_USAGE;
    }
    if (!defined $option{targets} && !(defined $option{peer} && defined $option{user} && defined $option{'auth-file'}
            && defined $option{'priv-file'})) {
        print STDERR "outlet_set_time.pl: --targets, or --peer with --user, --auth-file and --priv-file, is required\n";
        return $EXIT_USAGE;
    }
    # The default record pattern names outlet 8 of PDU1; another unit or object names its own record pattern.
    my $default_outlet = $option{unit} eq $DEFAULT_UNIT
        && (!defined $option{object} || $option{object} eq $DEFAULT_OBJECT);
    if (!defined $option{'record-pattern'}) {
        if (!$default_outlet) {
            print STDERR "outlet_set_time.pl: --record-pattern is required for another unit or object\n";
            return $EXIT_USAGE;
        }
        $option{'record-pattern'} = $DEFAULT_PATTERN;
    }
    if (defined $option{object} && $option{object} !~ /\A\d+(?:\.\d+)+\z/) {
        print STDERR "outlet_set_time.pl: --object must be a numeric object identifier\n";
        return $EXIT_USAGE;
    }
    if ($option{'put-on'} == $option{'put-off'} || $option{'read-on'} == $option{'read-off'}) {
        print STDERR "outlet_set_time.pl: the values of on and off must differ\n";
        return $EXIT_USAGE;
    }
    my ($put_on, $put_off, $read_on, $read_off) = @option{qw(put-on put-off read-on read-off)};
    my $unit = $option{unit};

    # Guards: nothing is started or sent before they pass.
    my $flag = write_allowed($option{'flag-file'});
    my $pattern = $option{'record-pattern'};
    if (!$flag || $option{record} !~ /$pattern/ || $option{repeat} < 1 || $option{repeat} > $MAX_REPEAT) {
        print JSON::PP->new->canonical->encode({ refused => JSON::PP::true,
            write_flag => $flag ? JSON::PP::true : JSON::PP::false }), "\n";
        return $EXIT_REFUSED;
    }
    my ($caput, $caget) = map { ca_tool($option{'ca-bin'}, $_) } qw(caput caget);
    my %target;
    if (defined $option{peer}) {
        %target = (address => $option{peer}, user => $option{user}, authAlgorithm => 'SHA', privAlgorithm => 'AES',
            authSecretFile => $option{'auth-file'}, privSecretFile => $option{'priv-file'});
    }
    else {
        my $decoded = JSON::PP->new->decode(slurp($option{targets}));
        die "$option{targets}: expected an object with targets\n" unless ref($decoded) eq 'HASH' && ref($decoded->{targets}) eq 'ARRAY';
        my ($entry) = grep { ref($_) eq 'HASH' && ($_->{label} // '') eq $unit } @{ $decoded->{targets} };
        die "$option{targets}: no target $unit\n" unless $entry;
        %target = %$entry;
        $target{address} .= ':' . ($entry->{port} // $UNIT_PORT);
    }

    my @changes;                           # [wall time in ms, state or undef for a failed reading]
    my $buffer = '';
    my $watch_pid = open(my $watch, '-|');
    defined $watch_pid or die "watch: fork: $!\n";
    # The observer reads the object it was built for unless the object is given.
    exec_or_exit($option{'watch-bin'}, $unit, $target{address}, $target{user}, $target{authAlgorithm},
        $target{privAlgorithm}, $target{authSecretFile}, $target{privSecretFile}, $WATCH_TIMEOUT_MS, $WATCH_SECONDS,
        defined $option{object} ? ($option{object}) : ()) if !$watch_pid;
    my $select = IO::Select->new($watch);
    # Reads the lines the observer has printed, waiting at most the given seconds for the first.
    my $drain = sub {
        my ($seconds) = @_;
        while ($select->can_read($seconds)) {
            my $read = sysread($watch, my $chunk, 4096);
            last unless $read;
            $buffer .= $chunk;
            $seconds = 0;
        }
        while ($buffer =~ s/^([^\n]*)\n//) {
            my ($stamp, $value) = split ' ', $1;
            next unless defined $value && $stamp =~ /^\d+$/;
            push @changes, [ $stamp + 0, $value =~ /^\d+$/ ? $value + 0 : undef ];
        }
        return;
    };
    my $state = sub {
        my @valid = grep { defined $_->[1] } @changes;
        return @valid ? $valid[-1] : undef;
    };
    local $ENV{EPICS_CA_ADDR_LIST} = $option{'ca-addr'};
    local $ENV{EPICS_CA_AUTO_ADDR_LIST} = 'NO';
    my $alarm = sub {
        return map { my $text = run_capture($caget, '-t', "$option{record}.$_"); $text =~ s/^\s+|\s+$//g;
            length $text ? $text : '?' } qw(SEVR STAT);
    };
    # Puts one value and waits until the observer reads the value that stands for the same state.
    my $transition = sub {
        my ($value, $expected) = @_;
        my $put = now_ms();
        run_capture($caput, $option{record}, $value);
        my $returned = now_ms();
        my $end = time() + $option{'timeout-seconds'};
        while (time() < $end) {
            $drain->($POLL_SECONDS);
            my ($hit) = grep { $_->[0] >= $put && defined $_->[1] && $_->[1] == $expected } @changes;
            next unless $hit;
            my ($severity, $status) = $alarm->();
            return { to => $value, put_ms => round_to($put, 0), caput_return_ms => round_to($returned - $put, 1),
                changed_ms => $hit->[0], delta_ms => round_to($hit->[0] - $put, 1), sevr => $severity, stat => $status };
        }
        my ($severity, $status) = $alarm->();
        return { to => $value, put_ms => round_to($put, 0), timeout => JSON::PP::true, sevr => $severity, stat => $status };
    };

    my (@steps, $failed, $restored, $initial, $refusal);
    my $done = eval {
        my $end = time() + $FIRST_STATE_SECONDS;
        $drain->($POLL_SECONDS * 10) while time() < $end && !defined $state->();
        my $first = $state->();
        if (!$first || ($first->[1] != $read_on && $first->[1] != $read_off)) {
            $refusal = { error => 'initial state unreadable or not on/off', state => $first ? $first->[1] : undef };
            return 1;
        }
        $initial = $first->[1];
        my @order = $initial == $read_on ? ([$put_off, $read_off], [$put_on, $read_on])
            : ([$put_on, $read_on], [$put_off, $read_off]);
        REPEAT: for (1 .. $option{repeat}) {
            for my $pair (@order) {
                my $step = $transition->(@$pair);
                push @steps, $step;
                if ($step->{timeout}) { $failed = 1; last REPEAT; }
            }
        }
        # The decisions on the restore read every change the observer printed until a second ago.
        $drain->($POLL_SECONDS) for 1 .. $SETTLE_SECONDS / $POLL_SECONDS;
        my $current = $state->();
        if ($current && $current->[1] == $initial) {
            $restored = 1;
        }
        else {
            push @steps, { %{ $transition->($initial == $read_on ? ($put_on, $read_on) : ($put_off, $read_off)) },
                restore => JSON::PP::true };
            $drain->($POLL_SECONDS) for 1 .. $SETTLE_SECONDS / $POLL_SECONDS;
            $current = $state->();
            $restored = $current && $current->[1] == $initial ? 1 : 0;
        }
        1;
    };
    my $error = $done ? undef : $@;
    kill('TERM', $watch_pid);
    close($watch);
    die $error if defined $error;
    if ($refusal) {
        print JSON::PP->new->canonical->encode($refusal), "\n";
        return $EXIT_NO_STATE;
    }
    my $result = { record => $option{record}, initial_state => $initial, repeat => $option{repeat} + 0,
        failed => $failed ? JSON::PP::true : JSON::PP::false, restored => $restored ? JSON::PP::true : JSON::PP::false,
        steps => \@steps };
    my $line = JSON::PP->new->canonical->encode($result);
    print "$line\n";
    open(my $log, '>>', $option{log}) or die "cannot write $option{log}: $!\n";
    print {$log} POSIX::strftime('%Y-%m-%dT%H:%M:%SZ', gmtime()), " $line\n" or die "cannot write $option{log}: $!\n";
    close($log) or die "cannot close $option{log}: $!\n";
    return $failed || !$restored ? $EXIT_NOT_DONE : $EXIT_DONE;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "outlet_set_time.pl: $error";
    $status = $EXIT_FAULT;
};
exit $status;

__END__

=head1 NAME

outlet_set_time.pl - time the SET of one outlet of a unit through an IOC record

=head1 SYNOPSIS

outlet_set_time.pl --record RECORD --flag-file FILE --watch-bin PATH --log FILE --targets FILE [--repeat N]
[--ca-addr ADDRESS:PORT] [--ca-bin DIRECTORY] [--timeout-seconds N] [--record-pattern REGEX] [--unit LABEL]
[--object OID] [--put-on N] [--put-off N] [--read-on N] [--read-off N]

outlet_set_time.pl ... --peer HOST:PORT --user NAME --auth-file FILE --priv-file FILE in place of --targets

=head1 OPTIONS

=over 4

=item --record RECORD

The command record of the outlet in the IOC under test; it must match --record-pattern.

=item --record-pattern REGEX

The pattern the record must match. Without --unit and --object it defaults to C<^ALSUCL:PDU1:OutletCmd8_$>;
another unit or object needs it, or the run ends with exit 2 before anything is started.

=item --unit LABEL

The unit (C<PDU1>): the entry of --targets that is read and the label given to the observer.

=item --object OID

The numeric object identifier the observer reads; without it the observer reads the object it was built for, the
command object of outlet 8 (C<1.3.6.1.4.1.318.1.1.26.9.2.4.1.5.8>) in the build of C<build.sh>.

=item --put-on N, --put-off N

The values put to the record for on and off (1 and 2, those of the command object).

=item --read-on N, --read-off N

The values the observer reads for on and off (1 and 2); the state object of an outlet
(C<1.3.6.1.4.1.318.1.1.26.9.2.3.1.5.8> for outlet 8) reads on as 2 and off as 1.

=item --flag-file FILE

Must hold C<{"write": true}>; a missing or malformed file refuses the run.

=item --watch-bin PATH

The observer C<outlet_watch>, which prints C<E<lt>wall msE<gt> E<lt>stateE<gt>> for the first reading and every
change of the state of the outlet, and C<E<lt>wall msE<gt> error> when a reading fails; the timer skips the error
lines.

=item --log FILE

Receives one line per run: the UTC time and the result.

=item --targets FILE

A JSON object whose C<targets> list holds the entry of --unit with C<address>, optional C<port>, C<user>,
C<authAlgorithm>, C<privAlgorithm>, C<authSecretFile> and C<privSecretFile>; never printed.

=item --peer, --user, --auth-file, --priv-file

A fixture in place of --targets, with SHA and AES; never used on the units.

=item --repeat N

The number of off and on cycles, 1 to 5.

=item --ca-addr ADDRESS:PORT, --timeout-seconds N

The Channel Access address of the IOC (C<127.0.0.1:19101>) and the time allowed for one transition (30).

=item --ca-bin DIRECTORY

The directory of C<caput> and C<caget>; without it both are taken from C<PATH>. A tool that is not found ends the
run with exit 1 before anything is started or sent.

=back

=head1 OUTPUT

One JSON object: C<record>, C<initial_state>, C<repeat>, C<failed>, C<restored> and C<steps>, each step with
C<to> (the value put), C<put_ms>, C<caput_return_ms>, C<changed_ms>, C<delta_ms>, C<sevr> and C<stat>, or
C<timeout>, and C<restore> on the step that restores the original state.

=head1 EXIT STATUS

0 done and restored, 1 a fault of the tool, 2 a command line error (nothing started or sent), 5 refused by a guard
(nothing started or sent), 6 the initial state unreadable or not on or off, 7 a transition not completed in time or
the state not restored.

=cut
