#!/usr/bin/env perl
# Counts the errors of one IOC run: per unit, the alarm events of its input records in the window of one phase of
# a run.json written by phase_runner.py or measure_run.pl, read from a "camonitor -tsc" log; and over the whole
# IOC log, the error lines. With --list it prints the input records selected from a "dbl" listing instead.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use POSIX qw(mktime);
use Pod::Usage;

my $EXIT_REJECTED = 1;
my $EXIT_USAGE = 2;
my %INPUT_TYPE = map { $_ => 1 } qw(aai ai bi int64in longin lsi mbbi mbbiDirect stringin waveform);
my %SEVERITY = map { $_ => 1 } qw(MINOR MAJOR INVALID);
my $UNREAD_STATUS = 'UDF';
my $ABSENT_SHOWN = 5;
my $ECHO = qr/^\e\[/;
my $ERROR_TEXT = qr/error|fail/i;
my $ERROR_PREFIX = qr/^snmp3(?::| engine:)/;

sub lines_of {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    my @lines = map { s/\r?\n\z//r } <$in>;
    close($in) or die "cannot close $path: $!\n";
    return @lines;
}

# Returns the names of the input records of one device support from a listing of dbl "" "RTYP DTYP".
sub input_records {
    my ($path, $support) = @_;
    my @names;
    for my $line (lines_of($path)) {
        my ($name, $type, $dtyp) = $line =~ /^(\S+), "(\w+)", "([^"]*)"$/ or next;
        push @names, $name if $dtyp eq $support && $INPUT_TYPE{$type};
    }
    die "$path: no input record of the device support $support\n" unless @names;
    return @names;
}

# Seconds since the epoch of a local time text "YYYY-MM-DD HH:MM:SS.ffffff".
sub epoch_of {
    my ($text) = @_;
    my ($y, $mo, $d, $h, $mi, $s, $f) = $text =~ /^(\d{4})-(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d)(\.\d+)?$/
        or return undef;
    my $whole = mktime($s, $mi, $h, $d, $mo - 1, $y - 1900, 0, 0, -1);
    return defined $whole ? $whole + ($f // 0) : undef;
}

sub phase_window {
    my ($path, $phase) = @_;
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    my $run = JSON::PP->new->decode(do { local $/; <$in> });
    close($in) or die "cannot close $path: $!\n";
    my @found = grep { ref($_) eq 'HASH' && ($_->{name} // '') eq $phase } @{ $run->{phases} // [] };
    die "$path: expected one phase $phase, found " . scalar(@found) . "\n" unless @found == 1;
    my ($from, $to) = @{ $found[0] }{qw(start_wall end_wall)};
    die "$path: phase $phase has no start_wall and end_wall\n" unless defined $from && defined $to && $to > $from;
    return ($from, $to);
}

# Per unit: the input records, those in alarm when the window starts, the entries into alarm inside the window,
# those not read by the end of the window, and their sum as the alarm events. A record is read from its first line
# whose status is not UDF; before that it is not in alarm, so the wait for the first read after the start of the
# IOC is not counted, and a record that is still not read at the end of the window counts once. An input record
# without any line in the log rejects the input, as its alarms cannot be counted.
sub count_alarms {
    my ($path, $from, $to, $records) = @_;
    my (%alarm, %before, %read, %result, %seen);
    for my $line (lines_of($path)) {
        my ($name, $rest) = $line =~ /^(\S+)\s+(.*)$/ or next;
        next unless exists $records->{$name};
        my ($clock) = $rest =~ /\((\d{4}-\d\d-\d\d \d\d:\d\d:\d\d(?:\.\d+)?)\)/ or next;
        my $time = epoch_of($clock);
        next unless defined $time;
        $seen{$name} = 1;
        next if $time > $to;
        my @words = split ' ', $rest;
        my $in_alarm = (@words >= 2 && $SEVERITY{ $words[-1] }) ? 1 : 0;
        if ($in_alarm && $words[-2] eq $UNREAD_STATUS && !$read{$name}) {
            $in_alarm = 0;
        }
        else {
            $read{$name} = 1;
        }
        if ($time < $from) {
            $alarm{$name} = $in_alarm;
            next;
        }
        $before{$name} = $alarm{$name} // 0 unless exists $before{$name};
        $result{ $records->{$name} }{entries}++ if $in_alarm && !$alarm{$name};
        $alarm{$name} = $in_alarm;
    }
    my @absent = grep { !$seen{$_} } sort { $a cmp $b } keys %$records;
    if (@absent) {
        my $shown = join(' ', @absent[ 0 .. ($#absent < $ABSENT_SHOWN - 1 ? $#absent : $ABSENT_SHOWN - 1) ]);
        die "$path: no line for " . scalar(@absent) . " input records: $shown\n";
    }
    for my $name (keys %$records) {
        my $counts = $result{ $records->{$name} } //= {};
        $counts->{records}++;
        $counts->{entries} //= 0;
        $counts->{in_alarm_at_start} //= 0;
        $counts->{not_read} //= 0;
        my $start = exists $before{$name} ? $before{$name} : ($alarm{$name} // 0);
        $counts->{in_alarm_at_start}++ if $start;
        $counts->{not_read}++ unless $read{$name};
    }
    $_->{alarm_events} = $_->{entries} + $_->{in_alarm_at_start} + $_->{not_read} for values %result;
    return \%result;
}

sub main {
    my (@argv) = @_;
    my (%option, @units);
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'records=s', 'device-support=s', 'unit=s' => \@units,
        'camonitor=s', 'run-json=s', 'phase=s', 'ioc-log=s', 'list', 'help');
    if (!$parsed || @argv) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    if ($option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1);
        return 0;
    }
    for my $required (qw(records device-support)) {
        next if defined $option{$required};
        print STDERR "count_errors.pl: --$required is required\n";
        return $EXIT_USAGE;
    }
    my @names = input_records($option{records}, $option{'device-support'});
    if ($option{list}) {
        print "$_\n" for @names;
        return 0;
    }
    for my $required (qw(camonitor run-json ioc-log)) {
        next if defined $option{$required};
        print STDERR "count_errors.pl: --$required is required\n";
        return $EXIT_USAGE;
    }
    if (!@units) {
        print STDERR "count_errors.pl: --unit is required\n";
        return $EXIT_USAGE;
    }
    my %records;
    for my $name (@names) {
        my @matched = grep { index($name, $_->[0]) == 0 } map { [ split /=/, $_, 2 ] } @units;
        die "--unit: record $name matches " . scalar(@matched) . " prefixes\n" unless @matched == 1;
        $records{$name} = $matched[0][1];
    }
    my ($from, $to) = phase_window($option{'run-json'}, $option{phase} // 'A');
    my $alarms = count_alarms($option{camonitor}, $from, $to, \%records);
    my ($lines, $errors) = (0, 0);
    for my $line (lines_of($option{'ioc-log'})) {
        $lines++;
        next if $line =~ $ECHO || $line =~ /^#/;
        $errors++ if $line =~ $ERROR_TEXT || $line =~ $ERROR_PREFIX;
    }
    my $result = { window => { phase => $option{phase} // 'A', from => $from, to => $to },
        units => $alarms, log => { lines => $lines, error_lines => $errors } };
    print JSON::PP->new->canonical->pretty->encode($result);
    return 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "count_errors.pl: $error";
    $status = $EXIT_REJECTED;
};
exit $status;

__END__

=head1 NAME

count_errors.pl - alarm events of input records and error lines of the log of one IOC run

=head1 SYNOPSIS

count_errors.pl --records FILE --device-support NAME --list

count_errors.pl --records FILE --device-support NAME --unit PREFIX=LABEL... --camonitor FILE --run-json FILE
[--phase NAME] --ioc-log FILE

=head1 OPTIONS

=over 4

=item --records FILE

The output of C<dbl "" "RTYP DTYP"> of the IOC, lines C<NAME, "rtyp", "dtyp">; other lines are ignored. The input
records are those of an input record type whose DTYP is the device support.

=item --device-support NAME

The DTYP of the module, C<snmp3> or C<Snmp>.

=item --list

Prints the selected input records, one per line, and nothing else.

=item --unit PREFIX=LABEL

An input record whose name begins with PREFIX belongs to the unit LABEL. Each record must match one prefix.

=item --camonitor FILE

The output of C<camonitor -tsc> on the input records. A line is in alarm when its last word is C<MINOR>,
C<MAJOR> or C<INVALID>; its time is the client time in parentheses, a local time. A record is read from its first
line whose status, the word before the severity, is not C<UDF>; its lines before that are not in alarm. Every
input record must have a line in the log; an input record without one rejects the input.

=item --run-json FILE, --phase NAME

The C<run.json> of C<phase_runner.py> or C<measure_run.pl> and the phase whose C<start_wall> and C<end_wall>
bound the window, C<A> by default.

=item --ioc-log FILE

The IOC log of the run. An error line is a line that begins neither with an escape sequence (an echoed startup
command) nor with C<#>, and that holds C<error> or C<fail> in any case or begins with C<snmp3:> or
C<snmp3 engine:>.

=back

=head1 OUTPUT

JSON: the window; per unit the number of input records (C<records>), of records in alarm when the window starts
(C<in_alarm_at_start>, by their last line before it), of entries into alarm inside the window (C<entries>, a line
in alarm whose previous line was not), of records not read by the end of the window (C<not_read>), and their sum
C<alarm_events>; and the number of lines and of error lines of the log.

=head1 EXIT STATUS

0 when the counts were printed, 1 when an input was rejected, 2 for a command line error.

=cut
