#!/usr/bin/env perl
# Intervals between consecutive new values of one record, from the output of camonitor -tsc. A line holds the name,
# the server time, the client time in parentheses, the value and an optional status. Only an event whose value
# differs from the one before it is a new value. Prints one JSON object: the counts and the p50, p95 and maximum
# of the intervals on the server times and on the client times.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use POSIX ();
use Pod::Usage;

my $EXIT_REJECTED = 1;
my $EXIT_USAGE = 2;
my $TIME = qr/\d{4}-\d\d-\d\d \d\d:\d\d:\d\d(?:\.\d+)?/;
my $LINE = qr/^(\S+)\s+(<undefined>|$TIME)\s*\(($TIME)\)\s+(\S+)(.*)$/;
my $P95 = 0.95;

# Epoch seconds of a local time "YYYY-MM-DD HH:MM:SS[.fraction]".
sub parse_time {
    my ($text) = @_;
    my ($year, $month, $day, $hour, $minute, $second, $fraction) =
        $text =~ /^(\d{4})-(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d)(\.\d+)?$/ or die "not a time: $text\n";
    my $epoch = POSIX::mktime($second, $minute, $hour, $day, $month - 1, $year - 1900, 0, 0, -1);
    defined $epoch or die "not a time: $text\n";
    return $epoch + (defined $fraction ? "0$fraction" : 0);
}

sub milliseconds {
    my ($seconds) = @_;
    return sprintf('%.3f', $seconds * 1000) + 0;
}

# Count, median, the value at 95 percent of the sorted list and the maximum, in milliseconds.
sub summarize {
    my (@values) = @_;
    my @ordered = sort { $a <=> $b } @values;
    my $count = scalar @ordered;
    return { n => 0, p50_ms => undef, p95_ms => undef, max_ms => undef } unless $count;
    my $middle = int($count / 2);
    my $median = $count % 2 ? $ordered[$middle] : ($ordered[$middle - 1] + $ordered[$middle]) / 2;
    my $index = int($P95 * $count);
    $index = $count - 1 if $index > $count - 1;
    return { n => $count, p50_ms => milliseconds($median), p95_ms => milliseconds($ordered[$index]),
        max_ms => milliseconds($ordered[-1]) };
}

sub main {
    my (@argv) = @_;
    my %option;
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'start=s', 'end=s', 'help');
    if (!$parsed) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    if ($option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1);
        return 0;
    }
    if (@argv != 1) {
        print STDERR "interval_stats.pl: one file is required\n";
        return $EXIT_USAGE;
    }
    my ($path) = @argv;
    my $start = defined $option{start} ? parse_time($option{start}) : undef;
    my $end = defined $option{end} ? parse_time($option{end}) : undef;

    my (@events, %names);
    my ($unparsed, $invalid) = (0, 0);
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    while (my $line = <$in>) {
        $line =~ s/\n\z//;
        next unless $line =~ /\S/;
        my ($name, $server, $client, $value, $rest) = $line =~ $LINE;
        if (!defined $name) {
            $unparsed++;
            next;
        }
        $invalid++ if $rest =~ /INVALID|UDF/;
        next if $server eq '<undefined>';
        my ($server_time, $client_time) = (parse_time($server), parse_time($client));
        next if defined $start && $client_time < $start;
        next if defined $end && $client_time > $end;
        push @events, [ $server_time, $client_time, $value ];
        $names{$name} = 1;
    }
    close($in) or die "cannot close $path: $!\n";
    die 'more than one record in the input: ' . join(', ', sort { $a cmp $b } keys %names) . "\n" if keys %names > 1;

    my (@new, $previous);
    for my $event (@events) {
        push @new, $event if !defined $previous || $event->[2] ne $previous;
        $previous = $event->[2];
    }
    my @server_gaps = map { $new[$_][0] - $new[ $_ - 1 ][0] } 1 .. $#new;
    my @client_gaps = map { $new[$_][1] - $new[ $_ - 1 ][1] } 1 .. $#new;
    print JSON::PP->new->canonical->encode({
        events => scalar(@events), new_values => scalar(@new), unparsed_lines => $unparsed,
        invalid_or_undefined_lines => $invalid, interval_server_time => summarize(@server_gaps),
        interval_client_time => summarize(@client_gaps) }), "\n";
    return 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "interval_stats.pl: $error";
    $status = $EXIT_REJECTED;
};
exit $status;

__END__

=head1 NAME

interval_stats.pl - intervals between new values of one record in a camonitor -tsc log

=head1 SYNOPSIS

interval_stats.pl [--start TIME] [--end TIME] FILE

=head1 OPTIONS

=over 4

=item --start TIME, --end TIME

Local times as C<camonitor> prints them (C<YYYY-MM-DD HH:MM:SS.ffffff>); only lines whose client time lies from
the start to the end are counted as events.

=item FILE

Lines of one record: the name, the server time, the client time in parentheses, the value and an optional status.
A line whose server time is C<E<lt>undefinedE<gt>> is not an event.

=back

=head1 OUTPUT

One JSON object: C<events>, C<new_values>, C<unparsed_lines>, C<invalid_or_undefined_lines>, and
C<interval_server_time> and C<interval_client_time>, each with C<n>, C<p50_ms>, C<p95_ms> and C<max_ms>.

=head1 EXIT STATUS

0 when the report was printed, 1 when the input was rejected, 2 for a command line error.

=cut
