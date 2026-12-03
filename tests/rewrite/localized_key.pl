#!/usr/bin/env perl
# Checks of the localized key program of the module against the published key localization samples of RFC 3414,
# appendix A.3: the passphrase "maplesyrup" and the engine ID 000000000000000000000002. The program runs from the
# products directory into new directories of the output, and every check reads the files it wrote.
#
#   check            input                                expected, source
#   md5-auth-key     MD5, authentication key file         526f5eed9fcce26f8964c2930787d82b (A.3.1)
#   sha-auth-key     SHA, authentication key file         6695febc9288e36282235fc7151f128497b38f3f (A.3.2)
#   sha-aes-priv-key SHA and AES, privacy key file        the first 16 bytes of the A.3.2 key (RFC 3826, 3.1.2.1)
#   key-file-mode    both key files of the SHA run        0600
#   profile-fields   standard output of the SHA run       the algorithms, both key files and the engine ID
#
# usage: localized_key.pl PRODUCTS OUTPUT
# Language level: Perl 5.26, core modules only.
use strict;
use warnings;
use JSON::PP;

my $PASSPHRASE = 'maplesyrup';
my $ENGINE = '000000000000000000000002';
my %EXPECTED = (MD5 => '526f5eed9fcce26f8964c2930787d82b', SHA => '6695febc9288e36282235fc7151f128497b38f3f');
my $PRIV_BYTES = 16;

my @checks;

sub check {
    my ($name, $actual, $expected) = @_;
    my $passed = (defined $actual && $actual eq $expected) ? 1 : 0;
    push @checks, { name => $name, passed => $passed ? JSON::PP::true : JSON::PP::false, actual => $actual,
                    expected => $expected };
    printf "%s %s actual=[%s] expected=[%s]\n", $passed ? 'PASS' : 'FAIL', $name, defined $actual ? $actual : 'undefined',
        $expected;
    return;
}

sub write_file {
    my ($path, $text) = @_;
    open(my $fh, '>', $path) or die "cannot write $path: $!\n";
    print {$fh} $text or die "cannot write $path: $!\n";
    close($fh) or die "cannot close $path: $!\n";
    return;
}

sub read_line {
    my ($path) = @_;
    open(my $fh, '<', $path) or return 'absent';
    my $line = <$fh>;
    close($fh);
    return 'empty' if !defined $line;
    chomp $line;
    return $line;
}

# Runs the program for one authentication algorithm, with AES, and returns its standard output and exit status.
sub run_tool {
    my ($products, $output, $algorithm) = @_;
    my $dir = "$output/$algorithm";
    mkdir $dir, 0700 or die "cannot create $dir: $!\n";
    my @command = ('perl', "$products/snmp3LocalizedKey.pl", '--auth-algorithm', $algorithm,
                   '--auth-passphrase-file', "$output/passphrase", '--priv-algorithm', 'AES',
                   '--priv-passphrase-file', "$output/passphrase", '--engine-id', $ENGINE, '--output-directory', $dir);
    open(my $out, '-|', @command) or die "cannot run the key program: $!\n";
    local $/;
    my $text = <$out> // '';
    close($out);
    return ($text, $? >> 8, $dir);
}

sub main {
    my ($products, $output) = @_;
    (defined $output && -d $output) or die "usage: localized_key.pl PRODUCTS OUTPUT\n";
    my $old = umask 077;
    write_file("$output/passphrase", "$PASSPHRASE\n");
    umask $old;
    my ($md5_text, $md5_status, $md5_dir) = run_tool($products, $output, 'MD5');
    check('md5-exit', $md5_status, 0);
    check('md5-auth-key', read_line("$md5_dir/auth.key"), $EXPECTED{MD5});
    my ($sha_text, $sha_status, $sha_dir) = run_tool($products, $output, 'SHA');
    check('sha-exit', $sha_status, 0);
    check('sha-auth-key', read_line("$sha_dir/auth.key"), $EXPECTED{SHA});
    check('sha-aes-priv-key', read_line("$sha_dir/priv.key"), substr($EXPECTED{SHA}, 0, 2 * $PRIV_BYTES));
    check('key-file-mode', join(' ', map { -e $_ ? sprintf('%04o', (stat $_)[2] & 07777) : 'absent' }
                                     "$sha_dir/auth.key", "$sha_dir/priv.key"), '0600 0600');
    my $fields = eval { decode_json($sha_text) } // {};
    check('profile-fields', join(' ', map { "$_=" . ($fields->{$_} // 'absent') }
                                      qw(authAlgorithm authKeyFile privAlgorithm privKeyFile keyEngineId)),
          "authAlgorithm=SHA authKeyFile=$sha_dir/auth.key privAlgorithm=AES privKeyFile=$sha_dir/priv.key "
          . "keyEngineId=$ENGINE");
    my $passed = (!grep { !$_->{passed} } @checks) ? 1 : 0;
    write_file("$output/results.json", JSON::PP->new->canonical->pretty->encode(
        { scope => 'localized-key', passed => $passed ? JSON::PP::true : JSON::PP::false, checks => \@checks }));
    printf "%s: %s/results.json\n", $passed ? 'PASS' : 'FAIL', $output;
    return $passed ? 0 : 1;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "localized_key.pl: $error";
    $status = 2;
};
exit $status;
