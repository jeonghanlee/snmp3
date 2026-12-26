#!/usr/bin/env perl
# The return of a unit after a loss of its link, from a run directory of measure_run.pl and the time of the restore:
# the first reply of the unit at its relay after the restore, and from the restore and from that reply the time to the
# first line without an alarm status of one record and, with a list of input records, of the last of them. Prints one
# JSON object.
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
my $SETTLE_SECONDS = 10;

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

sub seconds {
    my ($value) = @_;
    return defined $value ? sprintf('%.3f', $value) + 0 : undef;
}

sub main {
    my (@argv) = @_;
    my %option;
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'run-dir=s', 'relay=s', 'restore=s', 'cut=s', 'settle=f',
        'record=s', 'inputs=s', 'prefix=s', 'help');
    if ($parsed && $option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1, -output => \*STDOUT);
        return 0;
    }
    if (!$parsed || @argv || grep { !defined $option{$_} } qw(run-dir relay restore record)) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    defined $option{inputs} == defined $option{prefix} or die "--inputs and --prefix: give both or neither\n";
    my $restore = time_of($option{restore});
    my $cut = defined $option{cut} ? time_of($option{cut}) : undef;
    my $settle = $option{settle} // $SETTLE_SECONDS;
    !defined $cut || ($settle >= 0 && $cut + $settle < $restore)
        or die "--cut, --settle and --restore: the cut must last longer than the settle time\n";

    my @datagrams = relay_lines("$option{'run-dir'}/relay-$option{relay}.jsonl");
    my ($first) = grep { $_->{dir} eq 'reply' && $_->{wall} >= $restore } @datagrams;
    defined $first or die "relay-$option{relay}.jsonl: no reply after the restore\n";
    my $reply = $first->{wall};
    my $in_cut;
    $in_cut = grep { $_->{dir} eq 'reply' && $_->{wall} > $cut + $settle && $_->{wall} < $restore } @datagrams
        if defined $cut;

    my %wanted = ($option{record} => 1);
    if (defined $option{inputs}) {
        $wanted{$_} = 1 for grep { length && index($_, $option{prefix}) == 0 } lines_of($option{inputs});
    }
    my %valid;
    for my $line (lines_of("$option{'run-dir'}/camonitor.log")) {
        my ($name, $clock, $value, $rest) = $line =~ $LINE or next;
        next unless $wanted{$name} && !defined $valid{$name};
        my @words = split ' ', $rest;
        next if @words >= 2 && $SEVERITY{ $words[-1] };
        my $time = local_time($clock);
        $valid{$name} = $time if $time >= $restore;
    }
    my $record = $valid{ $option{record} };
    my %result = (first_reply_after_restore_s => seconds($reply - $restore),
        record_valid_after_restore_s => seconds(defined $record ? $record - $restore : undef),
        record_valid_after_first_reply_s => seconds(defined $record ? $record - $reply : undef));
    $result{replies_in_cut} = $in_cut if defined $cut;
    if (defined $option{inputs}) {
        my @names = grep { index($_, $option{prefix}) == 0 } keys %wanted;
        my @times = sort { $a <=> $b } map { $valid{$_} } grep { defined $valid{$_} } @names;
        $result{inputs} = scalar @names;
        $result{inputs_valid} = scalar @times;
        my $all = @names && @times == @names;
        $result{all_inputs_valid_after_restore_s} = seconds($all ? $times[-1] - $restore : undef);
        $result{all_inputs_valid_after_first_reply_s} = seconds($all ? $times[-1] - $reply : undef);
    }
    print JSON::PP->new->canonical->encode(\%result), "\n";
    return 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "return_times.pl: $error";
    $status = $EXIT_REJECTED;
};
exit $status;

__END__

=head1 NAME

return_times.pl - time from the restore of a link and from the first reply of the unit to its first valid values

=head1 SYNOPSIS

return_times.pl --run-dir DIRECTORY --relay LABEL --restore TIME --record NAME [--cut TIME [--settle SECONDS]]
[--inputs FILE --prefix PREFIX]

=head1 OPTIONS

=over 4

=item --run-dir DIRECTORY

A run directory of C<measure_run.pl> with C<camonitor.log> and the relay log of the unit.

=item --relay LABEL

The label of the unit; its relay log is C<relay-LABEL.jsonl>.

=item --restore TIME, --cut TIME

The time of the restore of the link, and optionally of the cut: epoch seconds, a UTC time as
C<2026-12-25T01:04:55.45Z>, or a local time as C<2026-12-24 17:04:55.45>.

=item --settle SECONDS

The time after the cut in which replies of the unit are not counted, because a cut takes effect some seconds after
its command; 10 when not given.

=item --record NAME

The record whose first line without an alarm status after the restore is timed.

=item --inputs FILE --prefix PREFIX

The names of the input records, one in each line, and the beginning of the names of the unit. The last of these
records to show a line without an alarm status is timed as well.

=back

=head1 OUTPUT

One JSON object: C<first_reply_after_restore_s>, C<record_valid_after_restore_s>,
C<record_valid_after_first_reply_s>; with C<--cut>, C<replies_in_cut> (replies of the unit between the
settle time after the cut and the restore); with C<--inputs>, C<inputs>,
C<inputs_valid>, C<all_inputs_valid_after_restore_s> and C<all_inputs_valid_after_first_reply_s>. A time is null
when the record, or one of the input records, showed no such line. The times of the records are the client times
of the monitor.

=head1 EXIT STATUS

0 when the times were computed, 1 when an input was rejected, 2 for a command line error.

=cut
