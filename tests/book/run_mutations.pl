#!/usr/bin/env perl
# Runs test_check_book.bash on the unchanged checker and on one changed copy for each row of the mutation table, and
# compares the checks that fail with the row. The unchanged checker must pass before a row runs, and a change must
# apply exactly once.
use strict;
use warnings;
use Digest::SHA;
use File::Basename qw(dirname);
use File::Spec;
use JSON::PP;

my $HERE = File::Spec->rel2abs(dirname(__FILE__));

sub content_of {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    local $/;
    my $content = <$in>;
    close($in) or die "cannot close $path: $!\n";
    return $content;
}

sub write_file {
    my ($path, $content) = @_;
    open(my $out, '>:raw', $path) or die "cannot write $path: $!\n";
    print {$out} $content or die "cannot write $path: $!\n";
    close($out) or die "cannot close $path: $!\n";
    return;
}

# Runs the test on a checker. Returns the exit status, the failed checks and the number of passed ones.
sub run_test {
    my ($program, $directory) = @_;
    my $log = "$directory.log";
    my $pid = fork();
    defined $pid or die "cannot fork: $!\n";
    if (!$pid) {
        open(STDOUT, '>', $log) or die "cannot write $log: $!\n";
        open(STDERR, '>&', \*STDOUT) or die "cannot join the outputs: $!\n";
        exec { 'bash' } 'bash', "$HERE/test_check_book.bash", '--output', $directory, '--program', $program
            or die "cannot run the test: $!\n";
    }
    waitpid($pid, 0) == $pid or die "cannot wait for the test: $!\n";
    die "the test was killed by signal " . ($? & 127) . "\n" if $? & 127;
    my $status = $? >> 8;
    my $text = content_of($log);
    my @failed = sort { $a cmp $b } $text =~ /^\[ FAIL \] (\S+)$/mg;
    my $passed = () = $text =~ /^\[ PASS \] /mg;
    return ($status, \@failed, $passed);
}

sub main {
    my (@argv) = @_;
    die "usage: run_mutations.pl NEW_DIRECTORY\n" unless @argv == 1;
    my $output = File::Spec->rel2abs($argv[0]);
    mkdir $output or die "cannot create $output: $!\n";
    my $table = decode_json(content_of("$HERE/mutations/check_book.json"));
    my $source = content_of("$HERE/check_book.pl");

    my ($status, $failed, $passed) = run_test("$HERE/check_book.pl", "$output/unchanged");
    print "unchanged: exit $status, $passed passed, " . scalar(@$failed) . " failed\n";
    return 1 if $status != 0 || @$failed || !$passed;

    my $wrong = 0;
    for my $row (@{ $table->{mutations} }) {
        my $count = () = $source =~ /\Q$row->{old}\E/g;
        die "row $row->{id}: the old text occurs $count times\n" unless $count == 1;
        (my $changed = $source) =~ s/\Q$row->{old}\E/$row->{new}/;
        die "row $row->{id}: the change leaves the program as it was\n" if $changed eq $source;
        my $program = "$output/$row->{id}.pl";
        write_file($program, $changed);
        my ($exit, $fails) = run_test($program, "$output/$row->{id}");
        my @expected = sort { $a cmp $b } @{ $row->{intended} }, @{ $row->{also} };
        my $match = "@$fails" eq "@expected" && content_of($program) eq $changed;
        $wrong++ unless $match;
        printf "%s %s sha256=%s exit=%d failed=[%s] expected=[%s]\n", $match ? 'KILLED' : 'DIFFERENT', $row->{id},
            substr(Digest::SHA::sha256_hex($changed), 0, 16), $exit, "@$fails", "@expected";
    }
    printf "%d rows, %d not as expected\n", scalar @{ $table->{mutations} }, $wrong;
    return $wrong ? 1 : 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "run_mutations.pl: $error";
    $status = 2;
};
exit $status;
