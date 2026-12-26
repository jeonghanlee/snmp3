#!/usr/bin/env perl
# The interval between the replies of a unit that carry one record, in a window of a run directory of measure_run.pl.
# A record that shows no new value when the unit returns the same value twice hides a reply; the replies at the relay
# do not. The request that carries the record is found from the data: the request length whose reply comes right
# before most lines of the record. Prints one JSON object.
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
my $LINE = qr/^(\S+)\s+(?:<undefined>|$TIME)\s*\(($TIME)\)\s+(\S+)(.*)$/;
my %SEVERITY = map { $_ => 1 } qw(MINOR MAJOR INVALID);
my $FOLLOW_SECONDS = 0.002;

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

# A time of the command line: epoch seconds, a UTC time with Z, or a local time.
sub time_of {
    my ($text) = @_;
    return $text + 0 if $text =~ /^\d+(?:\.\d+)?$/;
    return utc_time($text) if $text =~ /Z$/;
    return local_time($text);
}

# The datagrams of a relay log: direction, wall time, length and message number of each line.
sub relay_lines {
    my ($path) = @_;
    my @datagrams;
    for my $line (lines_of($path)) {
        next unless $line =~ /^\{/;
        my $entry = eval { decode_json($line) } or next;
        push @datagrams, $entry;
    }
    return @datagrams;
}

sub milliseconds {
    my ($seconds) = @_;
    return sprintf('%.3f', $seconds * 1000) + 0;
}

sub main {
    my (@argv) = @_;
    my %option;
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'run-dir=s', 'relay=s', 'record=s', 'start=s', 'end=s', 'help');
    if ($parsed && $option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1, -output => \*STDOUT);
        return 0;
    }
    if (!$parsed || @argv || grep { !defined $option{$_} } qw(run-dir relay record start end)) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    my ($start, $end) = (time_of($option{start}), time_of($option{end}));
    $start < $end or die "--start and --end: two times, the end later\n";

    my @datagrams = relay_lines("$option{'run-dir'}/relay-$option{relay}.jsonl");
    my %length_of = map { $_->{msgid} => $_->{len} } grep { $_->{dir} eq 'request' && defined $_->{msgid} } @datagrams;
    my @replies = map { [ $_->{wall}, $length_of{ $_->{msgid} } ] }
        grep { $_->{dir} eq 'reply' && defined $_->{msgid} && defined $length_of{ $_->{msgid} } } @datagrams;
    my (%carried, $lines);
    for my $line (lines_of("$option{'run-dir'}/camonitor.log")) {
        my ($name, $clock) = $line =~ $LINE or next;
        next unless $name eq $option{record};
        my $time = local_time($clock);
        next unless $time >= $start && $time <= $end;
        $lines++;
        my $before;
        for my $reply (@replies) {
            last if $reply->[0] > $time + $FOLLOW_SECONDS;
            $before = $reply;
        }
        $carried{ $before->[1] }++ if defined $before;
    }
    %carried or die "camonitor.log: no line of $option{record} in the window follows a reply\n";
    my ($length) = sort { $carried{$b} <=> $carried{$a} || $a <=> $b } keys %carried;
    my @times = map { $_->[0] } grep { $_->[1] == $length && $_->[0] >= $start && $_->[0] <= $end } @replies;
    my $requests = grep { $_->{dir} eq 'request' && $_->{len} == $length && $_->{wall} >= $start && $_->{wall} <= $end }
        @datagrams;
    my @intervals = sort { $a <=> $b } map { $times[$_] - $times[ $_ - 1 ] } 1 .. $#times;
    my $middle = int(@intervals / 2);
    print JSON::PP->new->canonical->encode({ request_length => $length + 0, record_lines => $lines,
        lines_after_that_length => $carried{$length}, requests => $requests, replies => scalar @times,
        interval_ms => { n => scalar @intervals,
            p50 => @intervals ? milliseconds($intervals[$middle]) : undef,
            max => @intervals ? milliseconds($intervals[-1]) : undef } }), "\n";
    return 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "reply_intervals.pl: $error";
    $status = $EXIT_REJECTED;
};
exit $status;

__END__

=head1 NAME

reply_intervals.pl - interval between the replies of a unit that carry one record

=head1 SYNOPSIS

reply_intervals.pl --run-dir DIRECTORY --relay LABEL --record NAME --start TIME --end TIME

=head1 OPTIONS

=over 4

=item --run-dir DIRECTORY

A run directory of C<measure_run.pl> with C<camonitor.log> and the relay log of the unit.

=item --relay LABEL

The label of the unit; its relay log is C<relay-LABEL.jsonl>.

=item --record NAME

The record whose request is followed.

=item --start TIME, --end TIME

The window: epoch seconds, a UTC time as C<2026-12-25T01:04:55.45Z>, or a local time as C<2026-12-24 17:04:55.45>.

=back

=head1 OUTPUT

One JSON object: C<request_length> (the length in bytes of the request that carries the record), C<record_lines>
(lines of the record in the window), C<lines_after_that_length> (how many of them follow a reply to a request of
that length), C<requests> and C<replies> of that length in the window, and C<interval_ms> with C<n>, C<p50> and
C<max> of the intervals between consecutive replies.

The request is told by its length, so a window in which two requests of the unit have the same length mixes them.
When C<lines_after_that_length> is far below C<record_lines>, no request length explains the lines of the record, and
the intervals do not describe the record.

=head1 EXIT STATUS

0 when the intervals were computed, 1 when an input was rejected, 2 for a command line error.

=cut
