#!/usr/bin/env perl
# Transparent UDP relay that times SNMPv3 requests at the wire. A client sends to the listen address; the relay
# forwards each datagram to the unit, returns the answer of the unit to the sender, and writes the monotonic time
# of every datagram. A request and its answer are paired by the msgID of the plain SNMPv3 message header. Writes one
# JSON line per datagram to the log and one JSON summary to stdout at the end. The address of the unit is never
# printed. A control directory holds switches that take effect while the relay runs: a file there stops the
# forwarding of requests, delays the replies, or damages a number of them.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use IO::Handle;
use IO::Select;
use IO::Socket::INET;
use Pod::Usage;
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC time);

my $EXIT_REJECTED = 1;
my $EXIT_USAGE = 2;
my $LISTEN_ADDRESS = '127.0.0.1';
my $PEER_PORT = 161;
my $DATAGRAM_BYTES = 65535;
my $POLL_SECONDS = 0.2;
my $P95 = 0.95;
my $SEQUENCE = 0x30;
my $INTEGER = 0x02;
my $SNMP_VERSION_3 = 3;

# The length field of a BER element at $position: the length and the position of the content.
sub read_length {
    my ($bytes, $position) = @_;
    return if $position >= @$bytes;
    my $first = $bytes->[$position];
    return ($first, $position + 1) if $first < 0x80;
    my $count = $first & 0x7F;
    return if $position + $count >= @$bytes;
    my $length = 0;
    $length = $length * 256 + $bytes->[ $position + $_ ] for 1 .. $count;
    return ($length, $position + 1 + $count);
}

# A BER integer of $length bytes at $position, unsigned; undef when it does not lie within the datagram.
sub read_integer {
    my ($bytes, $position, $length) = @_;
    return if $position + $length > @$bytes;
    my $value = 0;
    $value = $value * 256 + $bytes->[ $position + $_ ] for 0 .. $length - 1;
    return $value;
}

# msgID of an SNMPv3 message; undef when the datagram is not one.
sub message_id {
    my ($data) = @_;
    my @bytes = unpack('C*', $data);
    return unless @bytes && $bytes[0] == $SEQUENCE;
    my ($length, $position) = read_length(\@bytes, 1);
    return unless defined $position && $position < @bytes && $bytes[$position] == $INTEGER;
    ($length, my $content) = read_length(\@bytes, $position + 1);
    return unless defined $content;
    my $version = read_integer(\@bytes, $content, $length);
    return unless defined $version && $version == $SNMP_VERSION_3;
    $position = $content + $length;
    return unless $position < @bytes && $bytes[$position] == $SEQUENCE;
    ($length, $position) = read_length(\@bytes, $position + 1);
    return unless defined $position && $position < @bytes && $bytes[$position] == $INTEGER;
    ($length, $content) = read_length(\@bytes, $position + 1);
    return unless defined $content;
    return read_integer(\@bytes, $content, $length);
}

sub milliseconds {
    my ($seconds) = @_;
    return sprintf('%.3f', $seconds * 1000);
}

# The first line of a switch file as numbers; an empty list when the file is absent or holds none.
sub switch_numbers {
    my ($path) = @_;
    return unless defined $path;
    open(my $in, '<', $path) or return;
    my $line = <$in> // '';
    close($in);
    return grep { /^\d+(?:\.\d+)?\z/ } split ' ', $line;
}

sub main {
    my (@argv) = @_;
    my %option = (seconds => 0, label => 'unit');
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'listen=s', 'peer=s', 'log=s', 'seconds=f', 'label=s',
        'control=s', 'help');
    if (!$parsed || @argv) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    if ($option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1);
        return 0;
    }
    for my $required (qw(listen peer log)) {
        next if defined $option{$required};
        print STDERR "udp_relay.pl: --$required is required\n";
        return $EXIT_USAGE;
    }
    my ($listen_address, $listen_port) = $option{listen} =~ /^(?:([0-9.]+):)?(\d+)$/
        or die "--listen expects [ADDRESS:]PORT\n";
    $listen_address //= $LISTEN_ADDRESS;
    my ($peer_host, $peer_port) = $option{peer} =~ /^([^:]+)(?::(\d+))?$/ or die "--peer expects HOST[:PORT]\n";
    $peer_port //= $PEER_PORT;

    my $front = IO::Socket::INET->new(Proto => 'udp', LocalAddr => $listen_address, LocalPort => $listen_port)
        or die "cannot listen on the given address: $!\n";
    my $back = IO::Socket::INET->new(Proto => 'udp') or die "cannot open a socket: $!\n";
    my $peer = pack_sockaddr_in($peer_port, inet_aton($peer_host) // die "the peer does not resolve\n");
    open(my $log, '>:raw', $option{log}) or die "cannot write $option{log}: $!\n";
    $log->autoflush(1);

    my $stop = 0;
    local $SIG{INT} = sub { $stop = 1 };
    local $SIG{TERM} = sub { $stop = 1 };
    my (%sent, $last_sender, @latencies);
    my ($requests, $unmatched_replies) = (0, 0);
    # The switches of the control directory carry the label of the relay, so that one directory serves several.
    my $control = $option{control} // $ENV{UDP_RELAY_CONTROL};
    my ($drop_file, $delay_file, $damage_file) = map { defined $control ? "$control/$_-$option{label}" : undef }
        qw(drop delay damage);
    my @held;
    my $select = IO::Select->new($front, $back);
    my $begin = clock_gettime(CLOCK_MONOTONIC);
    while (!$stop && !($option{seconds} && clock_gettime(CLOCK_MONOTONIC) - $begin >= $option{seconds})) {
        my $wait = $POLL_SECONDS;
        if (@held) {
            my $due = $held[0][0] - clock_gettime(CLOCK_MONOTONIC);
            $wait = $due < 0 ? 0 : $due if $due < $wait;
        }
        my @ready = $select->can_read($wait);
        # A delayed reply leaves when its time has come, in the order of its arrival.
        while (@held && $held[0][0] <= clock_gettime(CLOCK_MONOTONIC)) {
            my $late = shift @held;
            send($front, $late->[1], 0, $late->[2]);
        }
        for my $socket (@ready) {
            my $source = recv($socket, my $data, $DATAGRAM_BYTES, 0);
            next unless defined $source;
            my $now = clock_gettime(CLOCK_MONOTONIC);
            my $id = message_id($data);
            my $key = defined $id ? $id : 'none';
            my $line = sprintf('{"t": %.6f, "wall": %.6f, "dir": "%s", "len": %d, "msgid": %s', $now - $begin, time(),
                $socket == $front ? 'request' : 'reply', length($data), defined $id ? $id : 'null');
            if ($socket == $front) {
                $last_sender = $source;
                $requests++;
                if (defined $drop_file && -e $drop_file) { $line .= ', "dropped": true'; }
                else {
                    $sent{$key} = [ $now, $source ];
                    send($back, $data, 0, $peer) or die "cannot send to the unit: $!\n";
                }
            }
            else {
                my $entry = delete $sent{$key};
                my $target = $entry ? $entry->[1] : $last_sender;
                if ($entry) { push @latencies, $now - $entry->[0]; }
                else        { $unmatched_replies++; }
                my ($left, $size) = switch_numbers($damage_file);
                if (defined $size && $left > 0 && length($data) == $size) {
                    $data = substr($data, 0, -1);
                    $line .= ', "damaged": true';
                    open(my $out, '>', $damage_file) or die "cannot write $damage_file: $!\n";
                    print {$out} $left - 1, " $size\n";
                    close($out) or die "cannot close $damage_file: $!\n";
                }
                my ($delay) = switch_numbers($delay_file);
                # A reply without a client to return it to is logged and dropped.
                if (defined $target && defined $delay && $delay > 0) {
                    push @held, [ $now + $delay, $data, $target ];
                    $line .= ", \"delayed\": $delay";
                }
                elsif (defined $target) { send($front, $data, 0, $target); }
                $line .= ', "latency_ms": ' . ($entry ? milliseconds($now - $entry->[0]) : 'null');
            }
            print {$log} "$line}\n" or die "cannot write $option{log}: $!\n";
        }
    }
    close($log) or die "cannot close $option{log}: $!\n";

    my @ordered = sort { $a <=> $b } @latencies;
    my ($p50, $p95, $max) = ('null', 'null', 'null');
    if (@ordered) {
        my $middle = int(@ordered / 2);
        $p50 = milliseconds(@ordered % 2 ? $ordered[$middle] : ($ordered[ $middle - 1 ] + $ordered[$middle]) / 2);
        my $index = int($P95 * @ordered);
        $index = $#ordered if $index > $#ordered;
        $p95 = milliseconds($ordered[$index]);
        $max = milliseconds($ordered[-1]);
    }
    (my $label = $option{label}) =~ s/(["\\])/\\$1/g;
    printf "{\"label\": \"%s\", \"requests\": %d, \"paired\": %d, \"unanswered_requests\": %d, \"unmatched_replies\": %d, "
        . "\"latency_ms\": {\"p50\": %s, \"p95\": %s, \"max\": %s}}\n",
        $label, $requests, scalar(@latencies), scalar(keys %sent), $unmatched_replies, $p50, $p95, $max;
    return 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "udp_relay.pl: $error";
    $status = $EXIT_REJECTED;
};
exit $status;

__END__

=head1 NAME

udp_relay.pl - UDP relay that times SNMPv3 requests and replies

=head1 SYNOPSIS

udp_relay.pl --listen [ADDRESS:]PORT --peer HOST[:PORT] --log FILE [--seconds N] [--label NAME]
[--control DIRECTORY]

=head1 OPTIONS

=over 4

=item --listen [ADDRESS:]PORT

The numeric IPv4 address and the port the relay receives requests on; the address is 127.0.0.1 when not given.

=item --peer HOST[:PORT]

The unit that receives the requests; the port is 161 when not given. It is never printed.

=item --log FILE

Receives one JSON line per datagram: C<t> (seconds since the start, monotonic), C<wall> (epoch seconds), C<dir>
(C<request> or C<reply>), C<len>, C<msgid> (null for a datagram that is not SNMPv3) and, for a reply,
C<latency_ms> (null when no request with its msgID waits). A switch of the control directory adds C<dropped>,
C<delayed> or C<damaged> to the line of the datagram it acts on.

=item --seconds N

Ends the relay after N seconds; without it the relay runs until SIGINT or SIGTERM.

=item --label NAME

The name of the unit in the summary, and the last part of the names of its switch files.

=item --control DIRECTORY

A directory of switch files, read at every datagram; without the option, the directory that the environment
variable C<UDP_RELAY_CONTROL> names, which a relay started by C<measure_run.pl> inherits. Without either, the relay
has no switch.

=back

=head1 SWITCHES

Each file carries the label of the relay after a hyphen, and acts while it exists.

=over 4

=item drop-LABEL

A request is logged with C<"dropped": true> and is not forwarded to the unit. The content of the file is not read.

=item delay-LABEL

The first line holds a number of seconds. A reply is logged with C<"delayed"> and that number, and is passed on to
the client that much later.

=item damage-LABEL

The first line holds a count and a length in bytes. While the count is above 0, a reply of that length loses its
last byte, is logged with C<"damaged": true>, and the count in the file goes down by one.

=back

=head1 OUTPUT

At the end, one JSON object on stdout: C<label>, C<requests>, C<paired>, C<unanswered_requests>,
C<unmatched_replies>, and C<latency_ms> with C<p50>, C<p95> and C<max>.

=head1 EXIT STATUS

0 at a normal end, 1 when an input was rejected or a socket failed, 2 for a command line error.

=cut
