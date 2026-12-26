#!/usr/bin/env perl
# The time an IOC needs to give every input record of a unit a valid value, from a run directory of measure_run.pl:
# from the event "ioc started" of events.log to the first line without an alarm status of each record in
# camonitor.log. Prints one JSON object with, for each unit, the number of input records, how many became valid,
# and the time of the last one, and with the error lines of ioc.log by the rule of count_errors.pl.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use POSIX ();
use Pod::Usage;
use Time::Local qw(timegm);

my $EXIT_REJECTED = 1;
my $EXIT_USAGE = 2;
my $TIME = qr/\d{4}-\d\d-\d\d \d\d:\d\d:\d\d(?:\.\d+)?/;
my $LINE = qr/^(\S+)\s+(?:<undefined>|$TIME)\s*\(($TIME)\)\s+\S+(.*)$/;
my %SEVERITY = map { $_ => 1 } qw(MINOR MAJOR INVALID);
my $START_EVENT = 'ioc started';
my $ECHO = qr/^\e\[/;
my $ERROR_TEXT = qr/error|fail/i;
my $ERROR_PREFIX = qr/^snmp3(?::| engine:)/;
my $MISSING_SHOWN = 5;

# Epoch seconds of a local time "YYYY-MM-DD HH:MM:SS[.fraction]".
sub local_time {
    my ($text) = @_;
    my ($year, $month, $day, $hour, $minute, $second, $fraction) =
        $text =~ /^(\d{4})-(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d)(\.\d+)?$/ or die "not a time: $text\n";
    my $epoch = POSIX::mktime($second, $minute, $hour, $day, $month - 1, $year - 1900, 0, 0, -1);
    defined $epoch or die "not a time: $text\n";
    return $epoch + (defined $fraction ? "0$fraction" : 0);
}

# Epoch seconds of a UTC time "YYYY-MM-DDTHH:MM:SS[.fraction]Z".
sub utc_time {
    my ($text) = @_;
    my ($year, $month, $day, $hour, $minute, $second, $fraction) =
        $text =~ /^(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)(\.\d+)?Z$/ or die "not a UTC time: $text\n";
    return timegm($second, $minute, $hour, $day, $month - 1, $year) + (defined $fraction ? "0$fraction" : 0);
}

sub lines_of {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    my @lines = map { s/\r?\n\z//r } <$in>;
    close($in) or die "cannot close $path: $!\n";
    return @lines;
}

sub main {
    my (@argv) = @_;
    my (%option, @units);
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'run-dir=s', 'inputs=s', 'unit=s' => \@units, 'help');
    if ($parsed && $option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1, -output => \*STDOUT);
        return 0;
    }
    if (!$parsed || @argv || !@units || !defined $option{'run-dir'} || !defined $option{inputs}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    my %prefix;
    for my $unit (@units) {
        my ($text, $label) = $unit =~ /^([^=]+)=([^=]+)$/ or die "--unit: expected PREFIX=LABEL, got $unit\n";
        $prefix{$text} = $label;
    }
    my $started;
    for my $line (lines_of("$option{'run-dir'}/events.log")) {
        $started = utc_time($1) if $line =~ /^(\S+) \Q$START_EVENT\E$/;
    }
    defined $started or die "$option{'run-dir'}/events.log: no event \"$START_EVENT\"\n";

    my %unit_of;
    for my $name (grep { length } lines_of($option{inputs})) {
        my @matched = grep { index($name, $_) == 0 } keys %prefix;
        die "--unit: record $name matches " . scalar(@matched) . " prefixes\n" unless @matched == 1;
        $unit_of{$name} = $prefix{ $matched[0] };
    }
    my %valid;
    for my $line (lines_of("$option{'run-dir'}/camonitor.log")) {
        my ($name, $clock, $rest) = $line =~ $LINE or next;
        next unless exists $unit_of{$name} && !defined $valid{$name};
        my @words = split ' ', $rest;
        next if @words >= 2 && $SEVERITY{ $words[-1] };
        my $time = local_time($clock);
        $valid{$name} = $time - $started if $time >= $started;
    }
    my %units;
    for my $label (sort { $a cmp $b } values %prefix) {
        my @names = sort { $a cmp $b } grep { $unit_of{$_} eq $label } keys %unit_of;
        my @times = sort { $a <=> $b } map { $valid{$_} } grep { defined $valid{$_} } @names;
        my @missing = grep { !defined $valid{$_} } @names;
        splice(@missing, $MISSING_SHOWN) if @missing > $MISSING_SHOWN;
        $units{$label} = { inputs => scalar @names, valid => scalar @times, first_not_valid => \@missing,
            all_valid_s => (@names && @times == @names) ? sprintf('%.3f', $times[-1]) + 0 : undef };
    }
    # An echoed command and a comment are not counted, as in count_errors.pl.
    my ($lines, $errors) = (0, 0);
    for my $line (lines_of("$option{'run-dir'}/ioc.log")) {
        $lines++;
        next if $line =~ $ECHO || $line =~ /^#/;
        $errors++ if $line =~ $ERROR_TEXT || $line =~ $ERROR_PREFIX;
    }
    print JSON::PP->new->canonical->encode({ units => \%units, log => { lines => $lines, error_lines => $errors } }),
        "\n";
    return 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "start_times.pl: $error";
    $status = $EXIT_REJECTED;
};
exit $status;

__END__

=head1 NAME

start_times.pl - time from the start of an IOC to the first valid value of every input record

=head1 SYNOPSIS

start_times.pl --run-dir DIRECTORY --inputs FILE --unit PREFIX=LABEL [--unit PREFIX=LABEL]...

=head1 OPTIONS

=over 4

=item --run-dir DIRECTORY

A run directory of C<measure_run.pl> with C<events.log>, C<camonitor.log> and C<ioc.log>.

=item --inputs FILE

The names of the input records, one in each line; the list that C<measure_run.pl> took as C<--inputs>.

=item --unit PREFIX=LABEL

The records whose name begins with PREFIX belong to the unit LABEL. Every record of the list must match one prefix.

=back

=head1 OUTPUT

One JSON object: C<units>, with for each label C<inputs>, C<valid> (records that showed a line without an alarm
status after the start), C<all_valid_s> (seconds from the event C<ioc started> to the last of them on the client
time of the monitor, null when a record never became valid) and C<first_not_valid> (at most five such records);
and C<log>, with C<lines> of C<ioc.log> and C<error_lines>, the lines that hold C<error> or C<fail> or begin with C<snmp3:> or C<snmp3 engine:>, an echoed command and a comment
left out.

=head1 EXIT STATUS

0 when the times were computed, 1 when an input was rejected, 2 for a command line error.

=cut
