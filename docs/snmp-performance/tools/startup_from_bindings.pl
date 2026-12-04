#!/usr/bin/env perl
# Writes the startup file and the database of an IOC of the module from a database whose links name bindings
# ("@binding=<session>.<id> ..."): each link is rewritten to name its session and its object by MIB name, and the
# sessions are written as snmp3Session commands whose addresses come from environment variables and whose secrets
# are localized key files. With --subscribe the input records with a periodic SCAN read through subscriptions. The
# output holds no passphrase and no address except those given with --queue-limit.
use strict;
use warnings;
use File::Spec;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use Pod::Usage;

my $EXIT_REJECTED = 1;
my $EXIT_USAGE = 2;
my $ARCH = 'linux-x86_64';
my $STARTUP_NAME = 'startup.cmd';
my $DATABASE_NAME = 'records.db';
my @CA_ENVIRONMENT = (
    [ 'EPICS_CAS_INTF_ADDR_LIST', '127.0.0.1' ],
    [ 'EPICS_CA_SERVER_PORT', '19101' ],
    [ 'EPICS_CAS_AUTO_BEACON_ADDR_LIST', 'NO' ],
    [ 'EPICS_CAS_BEACON_ADDR_LIST', '' ],
    [ 'EPICS_CA_ADDR_LIST', '127.0.0.1:19101' ],
    [ 'EPICS_CA_AUTO_ADDR_LIST', 'NO' ],
);
my @PROFILE_FIELDS = qw(user securityLevel timeoutMs retries);
my @KEY_FIELDS = qw(authAlgorithm authKeyFile privAlgorithm privKeyFile keyEngineId);

sub slurp {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    local $/;
    my $text = <$in>;
    close($in) or die "cannot close $path: $!\n";
    return $text;
}

sub spill {
    my ($path, $text) = @_;
    die "refusing to replace $path\n" if -e $path;
    open(my $out, '>:raw', $path) or die "cannot write $path: $!\n";
    print {$out} $text or die "cannot write $path: $!\n";
    close($out) or die "cannot close $path: $!\n";
    return;
}

# Returns the records of a database file as hashes: type, name, and the ordered fields.
sub read_records {
    my ($path) = @_;
    my $text = slurp($path);
    my @records;
    while ($text =~ /^\s*record\(\s*(\w+)\s*,\s*"([^"]+)"\s*\)\s*\{(.*?)^\s*\}/msg) {
        my ($type, $name, $body) = ($1, $2, $3);
        my @fields;
        while ($body =~ /field\(\s*(\w+)\s*,\s*"((?:[^"\\]|\\.)*)"\s*\)/g) {
            push @fields, [ $1, $2 ];
        }
        push @records, { type => $type, name => $name, fields => \@fields };
    }
    die "no record in $path\n" unless @records;
    return @records;
}

# Returns record name => MIB name from files of lines "<record> <MODULE::name.index>".
sub read_names {
    my (@paths) = @_;
    my %names;
    for my $path (@paths) {
        for my $line (split /\r?\n/, slurp($path)) {
            next if $line =~ /^\s*(?:#|$)/;
            my ($record, $object, $rest) = split ' ', $line;
            die "$path: expected a record and a MIB name: $line\n"
                if !defined $object || defined $rest || $object !~ /^[\w-]+::\w+(?:\.\d+)+$/;
            die "$path: second name for $record\n" if exists $names{$record};
            $names{$record} = $object;
        }
    }
    return %names;
}

sub read_json {
    my ($path) = @_;
    my $value = JSON::PP->new->decode(slurp($path));
    die "$path: expected an object\n" unless ref($value) eq 'HASH';
    return $value;
}

# Returns the first profile of a configuration file, with the fields that the sessions take from it.
sub read_profile {
    my ($path) = @_;
    my $config = read_json($path);
    my $profiles = $config->{profiles};
    die "$path: expected one profile\n" unless ref($profiles) eq 'ARRAY' && @$profiles == 1 && ref($profiles->[0]) eq 'HASH';
    my $profile = $profiles->[0];
    for my $field (@PROFILE_FIELDS) {
        die "$path: profile field $field absent\n" unless defined $profile->{$field} && !ref($profile->{$field});
    }
    return $profile;
}

sub session_line {
    my ($name, $variable, $profile, $keys) = @_;
    my @options = ('version=3', map({ "$_=$profile->{$_}" } @PROFILE_FIELDS), map({ "$_=$keys->{$_}" } @KEY_FIELDS));
    return join(' ', 'snmp3Session', $name, "\$($variable)", @options) . "\n";
}

sub main {
    my (@argv) = @_;
    my (%option, @names, @adds, @sessions, @mibs, @limits);
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'database=s', 'config=s', 'names=s' => \@names,
        'add=s' => \@adds, 'session=s' => \@sessions, 'mib=s' => \@mibs, 'products=s', 'output-directory=s', 'subscribe',
        'queue-limit=s' => \@limits, 'help');
    if (!$parsed) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    if ($option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1);
        return 0;
    }
    for my $required (qw(database config products output-directory)) {
        next if defined $option{$required};
        print STDERR "startup_from_bindings.pl: --$required is required\n";
        return $EXIT_USAGE;
    }
    if (!@names || !@sessions || @argv) {
        print STDERR "startup_from_bindings.pl: --names and --session are required, and no other argument\n";
        return $EXIT_USAGE;
    }
    my $output = $option{'output-directory'};
    die "$output is not a directory\n" unless -d $output;

    my $profile = read_profile($option{config});
    my %names = read_names(@names);
    my %session;
    for my $item (@sessions) {
        my ($name, $variable, $directory) = $item =~ /^(\w+)=(\w+),(.+)$/
            or die "--session expects NAME=VARIABLE,KEY_DIRECTORY: $item\n";
        my $keys = read_json(File::Spec->catfile($directory, 'profile.json'));
        for my $field (@KEY_FIELDS) {
            die "$directory/profile.json: field $field absent\n" unless defined $keys->{$field} && !ref($keys->{$field});
        }
        die "second --session $name\n" if exists $session{$name};
        $session{$name} = session_line($name, $variable, $profile, $keys);
    }

    my @records = read_records($option{database});
    my %by_name = map { $_->{name} => $_ } @records;
    for my $item (@adds) {
        my ($new, $template, $name) = $item =~ /^([^=]+)=([^@]+)@(\w+)$/
            or die "--add expects NEW=TEMPLATE\@SESSION: $item\n";
        my $source = $by_name{$template} or die "--add: no record $template\n";
        die "--add: record $new exists\n" if exists $by_name{$new};
        my @fields = map { [@$_] } @{ $source->{fields} };
        for my $field (@fields) {
            $field->[1] =~ s/^\@binding=\w+\./\@binding=$name./ if $field->[0] =~ /^(?:INP|OUT)$/;
        }
        my $record = { type => $source->{type}, name => $new, fields => \@fields };
        push @records, $record;
        $by_name{$new} = $record;
    }

    my $database = '';
    my (%used, %subscription);
    for my $record (@records) {
        # The period of the subscription of an input record: its periodic SCAN in milliseconds, 0 for none.
        my ($scan) = map { $_->[1] } grep { $_->[0] eq 'SCAN' } @{ $record->{fields} };
        my $period = $option{subscribe} && defined $scan && $scan =~ /^(\d*\.?\d+) second$/ ? int($1 * 1000 + 0.5) : 0;
        $period = 0 unless grep { $_->[0] eq 'INP' } @{ $record->{fields} };
        $database .= "record($record->{type}, \"$record->{name}\") {\n";
        for my $field (@{ $record->{fields} }) {
            my ($key, $value) = @$field;
            if ($key =~ /^(?:INP|OUT)$/) {
                my ($name, $rest) = $value =~ /^\@binding=(\w+)\.\S+(.*)$/
                    or die "$record->{name}: $key is not a binding link: $value\n";
                die "$record->{name}: no --session $name\n" unless exists $session{$name};
                my $object = $names{ $record->{name} } or die "$record->{name}: no MIB name in --names\n";
                my $target = $name;
                if ($period) {
                    $target = "${name}P$period";
                    $subscription{$target} = "snmp3Subscription $target $name $period\n";
                }
                $value = "\@$target $object$rest";
                $used{$name} = 1;
            }
            $value = 'I/O Intr' if $key eq 'SCAN' && $period;
            $database .="    field($key, \"$value\")\n";
        }
        $database .= "}\n\n";
    }

    my $products = $option{products};
    my $startup = "on error break\n";
    $startup .= "epicsEnvSet(\"$_->[0]\", \"$_->[1]\")\n" for @CA_ENVIRONMENT;
    $startup .= "dbLoadDatabase(\"$products/dbd/snmp3Ioc.dbd\")\n"
        . "snmp3Ioc_registerRecordDeviceDriver(pdbbase)\n"
        . "snmp3WorkerPath(\"$products/bin/$ARCH/snmp3Worker\")\n"
        . "snmp3ProbePath(\"$products/bin/$ARCH/snmp3NativeProbe\")\n";
    $startup .= "snmp3Mib(\"$_\")\n" for @mibs;
    $startup .= $session{$_} for sort { $a cmp $b } keys %session;
    $startup .= $subscription{$_} for sort { $a cmp $b } keys %subscription;
    for my $item (@limits) {
        my ($address, $count, $bytes) = $item =~ /^([0-9A-Fa-f.:]+),(\d+),(\d+)$/
            or die "--queue-limit expects ADDRESS,COUNT,BYTES: $item\n";
        $startup .= "snmp3QueueLimit $address $count $bytes\n";
    }
    my $database_path = File::Spec->catfile($output, $DATABASE_NAME);
    $startup .= "dbLoadRecords(\"$database_path\")\n" . "iocInit\n";
    my @unused = grep { !$used{$_} } sort { $a cmp $b } keys %session;
    die "--session without a record: @unused\n" if @unused;

    spill($database_path, $database);
    spill(File::Spec->catfile($output, $STARTUP_NAME), $startup);
    printf "%d records, %d sessions\n", scalar(@records), scalar(keys %session);
    return 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "startup_from_bindings.pl: $error";
    $status = $EXIT_REJECTED;
};
exit $status;

__END__

=head1 NAME

startup_from_bindings.pl - startup file of a module IOC from a database of binding links

=head1 SYNOPSIS

startup_from_bindings.pl --database FILE --config FILE --names FILE... --session NAME=VARIABLE,KEY_DIRECTORY...
[--add NEW=TEMPLATE@SESSION]... [--mib PLACE]... [--subscribe] [--queue-limit ADDRESS,COUNT,BYTES]...
--products DIRECTORY --output-directory DIRECTORY

=head1 OPTIONS

=over 4

=item --database FILE

A database whose input and output links name bindings as C<@binding=E<lt>sessionE<gt>.E<lt>idE<gt>>, with
optional words after the binding, such as C<deadline_ms=11000>, which are kept.

=item --config FILE

A configuration file of the module with one profile; its C<user>, C<securityLevel>, C<timeoutMs> and C<retries>
become options of every session. Its secret files are not read.

=item --names FILE

Lines of a record name and the MIB name of its object (C<MODULE::name.index>); C<#> starts a comment. Given more
than once, the files are read together, and a record named twice is rejected.

=item --session NAME=VARIABLE,KEY_DIRECTORY

A session named as the first part of the binding IDs, whose address is the value of the environment variable
VARIABLE when the IOC starts, and whose keys are named by C<profile.json> of KEY_DIRECTORY, as the key program
C<snmp3LocalizedKey.pl> writes it.

=item --add NEW=TEMPLATE@SESSION

Adds a record NEW with the type and fields of the record TEMPLATE, on the session SESSION.

=item --mib PLACE

A directory or file of MIB modules, given to C<snmp3Mib>.

=item --subscribe

Every input record whose C<SCAN> is a period in seconds reads through a subscription of its session with that
period, named C<E<lt>sessionE<gt>PE<lt>millisecondsE<gt>>, and its C<SCAN> becomes C<I/O Intr>, so that the
records of one period of a session leave in one request. Without it every record keeps its C<SCAN> and its own
request.

=item --queue-limit ADDRESS,COUNT,BYTES

Writes C<snmp3QueueLimit> for the numeric address ADDRESS before the records are loaded. The sessions of one
address share one queue; one request of a subscription charges every record of it.

=item --products DIRECTORY

The top of the installed module, which holds C<dbd/snmp3Ioc.dbd> and C<bin/linux-x86_64>.

=item --output-directory DIRECTORY

An existing directory that receives C<startup.cmd> and C<records.db>, which must not exist yet.

=back

=head1 CHANNEL ACCESS

The startup file sets the Channel Access server and client of the IOC to the loopback interface and port 19101,
the default address of C<phase_runner.py> (C<--ca-addr>), with no beacons; two IOCs started from such files on one
host use the same port.

=head1 EXIT STATUS

0 when both files were written, 1 when an input was rejected, 2 for a command line error.

=cut
