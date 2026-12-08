#!/usr/bin/env perl
# UDP proxy of the loopback address that forwards every request to an agent at once and holds every response for a
# fixed delay before it returns it to the client that asked. One upstream socket per client keeps the responses of
# several clients apart. The first line of the standard output is the ready line with the port it listens on:
#   {"event":"delay_ready","port":N,"family":F,"delay_ms":D}
# It runs until SIGTERM or SIGINT and then exits with status 0.
#
# Language level: Perl 5.26; core modules only.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use IO::Select;
use IO::Socket::IP;
use Socket qw(AF_INET AF_INET6);
use Time::HiRes qw(clock_gettime CLOCK_MONOTONIC);

my $MAX_DATAGRAM = 65535;
my $IDLE_SECONDS = 0.05;
my $MAX_DELAY_MS = 1000;
my $USAGE = "usage: udp_delay.pl --family 4|6 --agent-port PORT --delay-ms MILLISECONDS\n";

my $running = 1;

sub open_socket {
    my ($family, $host, %peer) = @_;
    my $socket = IO::Socket::IP->new(Family => $family, Proto => 'udp', LocalHost => $host, LocalPort => 0, %peer)
        or die "cannot open a UDP socket on $host: $@\n";
    return $socket;
}

sub main {
    my (@argv) = @_;
    my %option;
    GetOptionsFromArray(\@argv, \%option, 'family=i', 'agent-port=i', 'delay-ms=i', 'help') or die $USAGE;
    if ($option{help}) {
        print $USAGE;
        return 0;
    }
    my ($kind, $port, $delay) = @option{qw(family agent-port delay-ms)};
    !@argv && defined $kind && defined $port && defined $delay or die $USAGE;
    $kind == 4 || $kind == 6 or die "the family is 4 or 6\n";
    $port >= 1024 && $port <= 65535 or die "the agent port is an unprivileged port\n";
    $delay >= 0 && $delay <= $MAX_DELAY_MS or die "the delay is 0 to $MAX_DELAY_MS ms\n";
    my ($family, $host) = $kind == 4 ? (AF_INET, '127.0.0.1') : (AF_INET6, '::1');

    my $listener = open_socket($family, $host);
    my $select = IO::Select->new($listener);
    my (%upstream, %client, @held);
    local $SIG{TERM} = sub { $running = 0 };
    local $SIG{INT} = sub { $running = 0 };
    local $| = 1;
    printf "{\"event\":\"delay_ready\",\"port\":%d,\"family\":%d,\"delay_ms\":%d}\n", $listener->sockport, $kind, $delay;

    while ($running) {
        my $now = clock_gettime(CLOCK_MONOTONIC);
        while (@held && $held[0]{due} <= $now) {
            my $response = shift @held;
            defined $listener->send($response->{packet}, 0, $response->{client})
                or warn "udp_delay.pl: cannot return a response: $!\n";
        }
        my $wait = @held ? $held[0]{due} - $now : $IDLE_SECONDS;
        $wait = $IDLE_SECONDS if $wait > $IDLE_SECONDS;
        $wait = 0 if $wait < 0;
        for my $socket ($select->can_read($wait)) {
            my $source = $socket->recv(my $packet, $MAX_DATAGRAM);
            next if !defined $source;
            if ($socket == $listener) {
                my $transport = $upstream{$source};
                if (!$transport) {
                    $transport = open_socket($family, $host, PeerHost => $host, PeerPort => $port);
                    $upstream{$source} = $transport;
                    $client{ fileno $transport } = $source;
                    $select->add($transport);
                }
                defined $transport->send($packet) or warn "udp_delay.pl: cannot forward a request: $!\n";
                next;
            }
            # Responses are held in arrival order: the delay is the same for all, so the order of release is kept.
            push @held, { due => clock_gettime(CLOCK_MONOTONIC) + $delay / 1000, packet => $packet,
                          client => $client{ fileno $socket } };
        }
    }
    return 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "udp_delay.pl: $error";
    $status = 2;
};
exit $status;
