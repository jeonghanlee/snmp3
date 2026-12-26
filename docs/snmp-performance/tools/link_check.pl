#!/usr/bin/env perl
# Judges one cut and restore of the link of a unit in a run that keeps the IOC up: from a "camonitor -tsc" log of
# the AMSG field of every input record, whose lines carry the message and the alarm of the record, and from the
# times of the cut and of the restore. It reports four checks and the messages seen per unit and interval.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use POSIX qw(mktime);
use Pod::Usage;

my $EXIT_FAILED = 1;
my $EXIT_USAGE = 2;
my $EXIT_REJECTED = 3;
my %INPUT_TYPE = map { $_ => 1 } qw(aai ai bi int64in longin lsi mbbi mbbiDirect stringin waveform);
my %SEVERITY = map { $_ => 1 } qw(MINOR MAJOR INVALID);
my $SILENT_MESSAGE = 'no reply';
my $FIELD = '.AMSG';
my $SETTLE_SECONDS = 10;
my $BACK_SECONDS = 30;
my $ABSENT_SHOWN = 5;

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

# Seconds since the epoch of a local time text "YYYY-MM-DD HH:MM:SS.ffffff", or of a number of seconds.
sub epoch_of {
    my ($text) = @_;
    return $text + 0 if $text =~ /^\d+(?:\.\d+)?$/;
    my ($y, $mo, $d, $h, $mi, $s, $f) = $text =~ /^(\d{4})-(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d)(\.\d+)?$/
        or return undef;
    my $whole = mktime($s, $mi, $h, $d, $mo - 1, $y - 1900, 0, 0, -1);
    return defined $whole ? $whole + ($f // 0) : undef;
}

# The events of every record of the list, in the order of the log: client time, alarm, message. A line without a
# status and a severity at its end is a line without alarm.
sub events_of {
    my ($path, $records) = @_;
    my %events;
    for my $line (lines_of($path)) {
        my ($name, $clock, $rest) = $line =~ /^(\S+)\Q$FIELD\E\s+.*?\((\d{4}-\d\d-\d\d \d\d:\d\d:\d\d(?:\.\d+)?)\)(.*)$/
            or next;
        next unless exists $records->{$name};
        my $time = epoch_of($clock);
        next unless defined $time;
        my @words = split ' ', $rest;
        my $alarm = (@words >= 2 && $SEVERITY{ $words[-1] }) ? 1 : 0;
        splice(@words, -2) if $alarm;
        push @{ $events{$name} }, { time => $time, alarm => $alarm, message => join(' ', @words) };
    }
    my @absent = grep { !$events{$_} } sort { $a cmp $b } keys %$records;
    if (@absent) {
        my $shown = join(' ', @absent[ 0 .. ($#absent < $ABSENT_SHOWN - 1 ? $#absent : $ABSENT_SHOWN - 1) ]);
        die "$path: no line for " . scalar(@absent) . " input records: $shown\n";
    }
    return \%events;
}

# The last event of a record at or before a time, or nothing when the record has none yet.
sub state_at {
    my ($events, $time) = @_;
    my $state;
    for my $event (@$events) {
        last if $event->{time} > $time;
        $state = $event;
    }
    return $state;
}

sub normal {
    my ($event) = @_;
    return defined $event && !$event->{alarm} && $event->{message} eq '' ? 1 : 0;
}

sub silent {
    my ($event) = @_;
    return defined $event && $event->{alarm} && $event->{message} eq $SILENT_MESSAGE ? 1 : 0;
}

# What a record showed in an interval: its state when the interval starts and every event inside it.
sub shown_in {
    my ($events, $from, $to) = @_;
    my @shown = grep { $_->{time} > $from && $_->{time} <= $to } @$events;
    my $start = state_at($events, $from);
    unshift @shown, $start if defined $start;
    return @shown;
}

sub label_of {
    my ($event) = @_;
    return ($event->{alarm} ? 'alarm' : 'normal') . ' [' . $event->{message} . ']';
}

sub main {
    my (@argv) = @_;
    my (%option, @units);
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'records=s', 'device-support=s', 'unit=s' => \@units,
        'amsg-log=s', 'cut=s', 'restore=s', 'cut-unit=s', 'settle=f', 'back=f', 'alarm-window=s', 'help');
    if ($parsed && $option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1, -output => \*STDOUT);
        return 0;
    }
    my @required = qw(records device-support amsg-log cut restore cut-unit);
    if (!$parsed || @argv || !@units || grep { !defined $option{$_} } @required) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    my %prefix;
    for my $unit (@units) {
        my ($text, $label) = $unit =~ /^([^=]+)=([^=]+)$/ or die "--unit: expected PREFIX=LABEL, got $unit\n";
        $prefix{$text} = $label;
    }
    my %labels = map { $_ => 1 } values %prefix;
    $labels{ $option{'cut-unit'} } or die "--cut-unit: $option{'cut-unit'} is not a label of --unit\n";
    my $cut = epoch_of($option{cut});
    my $restore = epoch_of($option{restore});
    defined $cut && defined $restore && $restore > $cut or die "--cut and --restore: two times, the restore later\n";
    my $settle = $option{settle} // $SETTLE_SECONDS;
    my $back = $option{back} // $BACK_SECONDS;
    $settle >= 0 && $cut + $settle < $restore or die "--settle: the cut must last longer than $settle s\n";
    $back >= 0 or die "--back: not negative\n";
    my ($window_from, $window_to);
    if (defined $option{'alarm-window'}) {
        my ($from, $to) = split /,/, $option{'alarm-window'}, 2;
        ($window_from, $window_to) = map { defined $_ ? epoch_of($_) : undef } $from, $to;
        defined $window_from && defined $window_to && $window_to > $window_from
            or die "--alarm-window: two times FROM,TO, the second later\n";
    }

    my %records;
    for my $name (input_records($option{records}, $option{'device-support'})) {
        my @matched = grep { index($name, $_) == 0 } keys %prefix;
        die "--unit: record $name matches " . scalar(@matched) . " prefixes\n" unless @matched == 1;
        $records{$name} = $prefix{ $matched[0] };
    }
    -r $option{'amsg-log'} or die "cannot read $option{'amsg-log'}\n";
    my $events = eval { events_of($option{'amsg-log'}, \%records) };
    if (!defined $events) {
        print STDERR "link_check.pl: $@";
        return $EXIT_REJECTED;
    }
    my $end = 0;
    for my $list (values %$events) {
        $end = $list->[-1]{time} if $list->[-1]{time} > $end;
    }
    $end = $restore + $back if $end < $restore + $back;

    my (%failed, %messages, %count, %alarmed);
    for my $name (sort { $a cmp $b } keys %records) {
        my $unit = $records{$name};
        my $list = $events->{$name};
        my $is_cut = $unit eq $option{'cut-unit'} ? 1 : 0;
        $count{$unit}++;
        if (defined $window_from) {
            $alarmed{$unit} //= 0;
            $alarmed{$unit}++ if grep { $_->{alarm} && $_->{time} > $window_from && $_->{time} <= $window_to } @$list;
        }
        my %interval = (before => [ 0, $cut ], cut => [ $cut + $settle, $restore ],
            back => [ $restore + $back, $end ]);
        for my $part (sort { $a cmp $b } keys %interval) {
            my ($from, $to) = @{ $interval{$part} };
            my @shown = $part eq 'before' ? grep { defined } state_at($list, $cut) : shown_in($list, $from, $to);
            $messages{$unit}{$part}{ label_of($_) }++ for @shown;
        }
        push @{ $failed{'before-normal'}{$unit} }, $name unless normal(state_at($list, $cut));
        if ($is_cut) {
            my @during = shown_in($list, $cut + $settle, $restore);
            push @{ $failed{'cut-unit-no-reply'}{$unit} }, $name if !@during || grep { !silent($_) } @during;
            my @after = shown_in($list, $restore + $back, $end);
            push @{ $failed{'back-normal'}{$unit} }, $name if !@after || grep { !normal($_) } @after;
        }
        else {
            my @whole = shown_in($list, $cut, $restore + $back);
            push @{ $failed{'other-units-normal'}{$unit} }, $name if !@whole || grep { !normal($_) } @whole;
        }
    }
    my @checks;
    for my $check (qw(before-normal cut-unit-no-reply other-units-normal back-normal)) {
        my %by_unit = map { $_ => scalar @{ $failed{$check}{$_} } } keys %{ $failed{$check} // {} };
        my @first = map { @{ $failed{$check}{$_} } } sort { $a cmp $b } keys %by_unit;
        splice(@first, $ABSENT_SHOWN) if @first > $ABSENT_SHOWN;
        push @checks, { name => $check, passed => %by_unit ? JSON::PP::false : JSON::PP::true,
            records_failed => \%by_unit, first_failed => \@first };
    }
    my $passed = (grep { !$_->{passed} } @checks) ? 0 : 1;
    my %report = (passed => $passed ? JSON::PP::true : JSON::PP::false,
        cut_unit => $option{'cut-unit'}, cut => $cut, restore => $restore, settle_seconds => $settle,
        back_seconds => $back, records => \%count, checks => \@checks, messages => \%messages);
    # The count of a window is a number beside the checks; it changes no check and no exit status.
    $report{alarm_window} = { from => $window_from, to => $window_to, records_in_alarm => \%alarmed }
        if defined $window_from;
    print JSON::PP->new->canonical->pretty->encode(\%report);
    return $passed ? 0 : $EXIT_FAILED;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "link_check.pl: $error";
    $status = $EXIT_USAGE;
};
exit $status;

__END__

=head1 NAME

link_check.pl - judge one cut and restore of the link of a unit

=head1 SYNOPSIS

link_check.pl --records FILE --device-support NAME --unit PREFIX=LABEL... --amsg-log FILE --cut TIME --restore TIME
--cut-unit LABEL [--settle SECONDS] [--back SECONDS] [--alarm-window FROM,TO]

=head1 DESCRIPTION

Reads the events of every input record from a C<camonitor -tsc> log of its C<AMSG> field and judges them against
the times at which the link of one unit was cut and restored. A line of that log holds the client time, the message
and, when the record is in alarm, its status and severity.

Four checks, each over the input records it names:

=over 4

=item before-normal

At the cut, every record of every unit is without alarm and without a message.

=item cut-unit-no-reply

From the settle time after the cut to the restore, every record of the cut unit is in alarm with the message
C<no reply>, in its state when the interval starts and in every event inside it.

=item other-units-normal

From the cut to the back time after the restore, every record of the other units is without alarm and without a
message.

=item back-normal

From the back time after the restore to the end of the log, every record of the cut unit is without alarm and
without a message.

=back

The report on the standard output is one JSON object: the checks with the number of failed records per unit and the
first failed names, the number of records per unit, and per unit and interval the states seen with their counts.

=head1 OPTIONS

=over 4

=item --records FILE, --device-support NAME

A listing of C<dbl "" "RTYP DTYP"> of the IOC and the device support whose input records are judged.

=item --unit PREFIX=LABEL

An input record whose name begins with PREFIX belongs to the unit LABEL. Each record must match one prefix.

=item --amsg-log FILE

The C<camonitor -tsc> log of C<RECORD.AMSG> for every input record. An input record without a line rejects the log.

=item --cut TIME, --restore TIME

The times of the cut and of the restore, as local time C<YYYY-MM-DD HH:MM:SS> with an optional fraction, the form
of the log, or as seconds since the epoch.

=item --cut-unit LABEL

The unit whose link was cut.

=item --settle SECONDS

The time after the cut from which the records of the cut unit must show C<no reply>, 10 when not given. It covers
the timeout of the first request.

=item --back SECONDS

The time after the restore from which the records of the cut unit must be normal, 30 when not given.

=item --alarm-window FROM,TO

Two times in the form of C<--cut>. The report then holds C<alarm_window>, with for each unit the number of input
records that showed a line with an alarm after FROM and not after TO. The checks and the exit status do not
change.

=back

=head1 EXIT STATUS

0 when every check passes, 1 when a check fails, 2 for a usage error or a file that cannot be read, 3 when the log
has no line for an input record.

=cut
