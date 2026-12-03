#!/usr/bin/env perl

# Computes the localized SNMPv3 keys of one user on one unit (RFC 3414, section 2.6 and appendix A.2), off the IOC
# host: the master key of each passphrase is the hash of the passphrase repeated to 1048576 bytes, and the localized
# key is the hash of the master key, the engine ID of the unit and the master key again. The privacy key is localized
# with the authentication hash and cut to the 16 bytes that DES and AES-128 use (RFC 3414, section 8.1.1.1; RFC 3826,
# section 3.1.2.1). The keys are written as hex text into new files of mode 0600, and the profile fields that name
# them are printed, so that a configuration of the module holds keys and no passphrase.
#
# Language level: Perl 5.26, core modules only (Digest::SHA is the package perl-Digest-SHA on Rocky Linux).

use strict;
use warnings;
use Digest::MD5 ();
use Digest::SHA ();
use Fcntl qw(O_WRONLY O_CREAT O_EXCL S_ISREG);
use File::Spec;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use Pod::Usage qw(pod2usage);

my $PROGRAM = 'snmp3LocalizedKey.pl';
my $EXPANDED_BYTES = 1048576;
my $PRIVACY_KEY_BYTES = 16;
my ($MIN_PASSPHRASE, $MAX_PASSPHRASE) = (8, 1024);
my ($MIN_ENGINE, $MAX_ENGINE) = (5, 32);
my $KEY_MODE = 0600;
my %HASH = (MD5 => sub { return Digest::MD5::md5($_[0]); }, SHA => sub { return Digest::SHA::sha1($_[0]); });
my %PRIVACY = map { $_ => 1 } qw(DES AES);
my ($AUTH_NAME, $PRIV_NAME) = ('auth.key', 'priv.key');
my ($EXIT_OK, $EXIT_FAILED, $EXIT_USAGE) = (0, 1, 2);

# Exception class of a command line error, which exits with the usage status.
package Usage { sub new { my ($class, $text) = @_; return bless { text => $text }, $class; } }

# The passphrase of a file under the rules the module applies to a secret file: a regular file of the effective
# user with no group or other permission bits, one optional line end, 8 to 1024 bytes and no control character.
sub passphrase {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or die "cannot open passphrase file $path: $!\n";
    my @stat = stat($in) or die "cannot read the status of $path: $!\n";
    S_ISREG($stat[2]) or die "passphrase file is not a regular file: $path\n";
    ($stat[4] == $> && ($stat[2] & 077) == 0) or die "passphrase file permissions rejected: $path\n";
    local $/;
    my $text = <$in>;
    defined $text or die "cannot read passphrase file $path: $!\n";
    close($in) or die "cannot close passphrase file $path: $!\n";
    $text =~ s/\r?\n\z//;
    (length($text) >= $MIN_PASSPHRASE && length($text) <= $MAX_PASSPHRASE && $text !~ /[\x00-\x1f\x7f]/)
        or die "passphrase content rejected: $path\n";
    return $text;
}

# The engine ID as bytes from hex text with an optional 0x prefix, under the bounds of the module's configuration.
sub engine_id {
    my ($text) = @_;
    $text =~ s/\A0[xX]//;
    ($text =~ /\A(?:[0-9a-fA-F]{2})+\z/ && length($text) >= 2 * $MIN_ENGINE && length($text) <= 2 * $MAX_ENGINE)
        or die Usage->new("engine ID must be hex text of $MIN_ENGINE to $MAX_ENGINE bytes\n");
    my $bytes = pack('H*', $text);
    ($bytes =~ /[^\x00]/ && $bytes =~ /[^\xff]/) or die Usage->new("engine ID of all zero or all 0xff bytes rejected\n");
    return $bytes;
}

# The localized key of a passphrase for an engine ID with a hash function.
sub localized_key {
    my ($hash, $passphrase, $engine) = @_;
    my $expanded = $passphrase x (int($EXPANDED_BYTES / length($passphrase)) + 1);
    my $master = $hash->(substr($expanded, 0, $EXPANDED_BYTES));
    return $hash->($master . $engine . $master);
}

# Writes the key as hex text and one line end into a new file of mode 0600; an existing file is never replaced.
sub write_key {
    my ($path, $key) = @_;
    sysopen(my $out, $path, O_WRONLY | O_CREAT | O_EXCL, $KEY_MODE) or die "cannot create key file $path: $!\n";
    chmod($KEY_MODE, $out) or die "cannot set the mode of $path: $!\n";
    print {$out} unpack('H*', $key), "\n" or die "cannot write key file $path: $!\n";
    close($out) or die "cannot close key file $path: $!\n";
    return;
}

sub main {
    my (@argv) = @_;
    my %option;
    GetOptionsFromArray(\@argv, \%option, 'auth-algorithm=s', 'auth-passphrase-file=s', 'priv-algorithm=s',
                        'priv-passphrase-file=s', 'engine-id=s', 'output-directory=s', 'help')
        or die Usage->new("invalid option\n");
    if ($option{help}) { pod2usage(-exitval => 'NOEXIT', -verbose => 1, -output => \*STDOUT); return $EXIT_OK; }
    @argv and die Usage->new("unexpected argument: $argv[0]\n");
    for my $name (qw(auth-algorithm auth-passphrase-file engine-id output-directory)) {
        defined $option{$name} or die Usage->new("--$name is required\n");
    }
    my $hash = $HASH{ $option{'auth-algorithm'} } or die Usage->new("--auth-algorithm must be MD5 or SHA\n");
    my $privacy = defined $option{'priv-algorithm'};
    $privacy == defined $option{'priv-passphrase-file'}
        or die Usage->new("--priv-algorithm and --priv-passphrase-file are given together\n");
    !$privacy || $PRIVACY{ $option{'priv-algorithm'} } or die Usage->new("--priv-algorithm must be DES or AES\n");
    my $engine = engine_id($option{'engine-id'});
    -d $option{'output-directory'} or die "output directory absent: $option{'output-directory'}\n";

    my %profile = (authAlgorithm => $option{'auth-algorithm'}, keyEngineId => unpack('H*', $engine));
    my @keys = ([$AUTH_NAME, 'authKeyFile', localized_key($hash, passphrase($option{'auth-passphrase-file'}), $engine)]);
    if ($privacy) {
        my $key = localized_key($hash, passphrase($option{'priv-passphrase-file'}), $engine);
        push @keys, [$PRIV_NAME, 'privKeyFile', substr($key, 0, $PRIVACY_KEY_BYTES)];
        $profile{privAlgorithm} = $option{'priv-algorithm'};
    }
    for my $entry (@keys) {
        my $path = File::Spec->rel2abs(File::Spec->catfile($option{'output-directory'}, $entry->[0]));
        write_key($path, $entry->[2]);
        $profile{ $entry->[1] } = $path;
    }
    print JSON::PP->new->canonical->encode(\%profile), "\n" or die "cannot write the profile fields: $!\n";
    return $EXIT_OK;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    if (ref $error eq 'Usage') { print STDERR "$PROGRAM: $error->{text}"; $status = $EXIT_USAGE; }
    else { print STDERR "$PROGRAM: $error"; $status = $EXIT_FAILED; }
};
exit $status;

__END__

=head1 NAME

snmp3LocalizedKey.pl - write the localized SNMPv3 keys of one user on one unit

=head1 SYNOPSIS

snmp3LocalizedKey.pl --auth-algorithm MD5|SHA --auth-passphrase-file FILE
[--priv-algorithm DES|AES --priv-passphrase-file FILE] --engine-id HEX --output-directory DIRECTORY

=head1 OPTIONS

=over 4

=item B<--auth-algorithm> MD5|SHA

The authentication algorithm of the user on the unit; the privacy key is localized with it too.

=item B<--auth-passphrase-file> FILE

The file of the authentication passphrase, of the effective user with no group or other permission bits.

=item B<--priv-algorithm> DES|AES

The privacy algorithm of the user (AES is AES-128); given with B<--priv-passphrase-file> for authPriv.

=item B<--priv-passphrase-file> FILE

The file of the privacy passphrase; it may be the file of the authentication passphrase.

=item B<--engine-id> HEX

The engine ID of the unit, as hex text with an optional 0x prefix.

=item B<--output-directory> DIRECTORY

The existing directory that receives auth.key and priv.key, which must not exist yet.

=back

=head1 OUTPUT

One JSON object on standard output with the profile fields authAlgorithm, authKeyFile, keyEngineId and, for
authPriv, privAlgorithm and privKeyFile.

=head1 EXIT STATUS

0 the key files were written; 1 a passphrase file, the output directory or a key file was rejected or failed;
2 a command line error.

=cut
