#!/usr/bin/env perl
# Runs tests/performance/test_tools.bash on the unchanged tools and on one changed copy of the tools directory for
# each row of the mutation table, and compares the checks that fail with the row. The unchanged tools must pass
# every check before a row runs. A change must apply exactly once and change the file. Each row leaves a result
# file with the checks that failed, the exit status of the test and the hash of the changed file.
use strict;
use warnings;
use Digest::SHA;
use File::Basename qw(dirname);
use File::Copy qw(copy);
use File::Spec;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use Pod::Usage;

my $EXIT_FAILED = 1;
my $EXIT_USAGE = 2;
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

sub sha256_of {
    my ($path) = @_;
    return Digest::SHA->new(256)->addfile($path, 'b')->hexdigest;
}

# Copies the regular files of a directory into a new directory, with their modes.
sub copy_tools {
    my ($from, $to) = @_;
    mkdir $to or die "cannot create $to: $!\n";
    opendir(my $dir, $from) or die "cannot read $from: $!\n";
    for my $name (sort { $a cmp $b } grep { -f "$from/$_" } readdir $dir) {
        copy("$from/$name", "$to/$name") or die "cannot copy $name: $!\n";
        chmod((stat "$from/$name")[2] & oct(7777), "$to/$name") or die "cannot set the mode of $name: $!\n";
    }
    closedir $dir;
    return;
}

# Runs the test on a tools directory. Returns its exit status, the checks that passed and those that failed.
sub run_test {
    my ($tools, $output, $products, $log) = @_;
    my @command = ('bash', "$HERE/test_tools.bash", '--output', $output, '--tools', $tools);
    push @command, '--products', $products if defined $products;
    my $pid = fork();
    defined $pid or die "cannot fork: $!\n";
    if (!$pid) {
        open(STDOUT, '>', $log) or die "cannot write $log: $!\n";
        open(STDERR, '>&', \*STDOUT) or die "cannot join the outputs: $!\n";
        exec @command or die "cannot run the test: $!\n";
    }
    waitpid($pid, 0);
    my $status = $? >> 8;
    my (@passed, @failed);
    for my $line (split /\n/, content_of($log)) {
        push @passed, $1 if $line =~ /^PASS (\S+) actual=/;
        push @failed, $1 if $line =~ /^FAIL (\S+) actual=/;
    }
    return ($status, \@passed, \@failed);
}

sub main {
    my (@argv) = @_;
    my %option;
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'output=s', 'products=s', 'tools=s', 'table=s', 'help');
    if ($parsed && $option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1, -output => \*STDOUT);
        return 0;
    }
    if (!$parsed || @argv || !defined $option{output}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    my $tools = $option{tools} // "$HERE/../../docs/snmp-performance/tools";
    my $table = decode_json(content_of($option{table} // "$HERE/mutations/tools.json"));
    my $output = File::Spec->rel2abs($option{output});
    mkdir $output or die "cannot create $output: $!\n";
    my $encoder = JSON::PP->new->canonical->pretty;

    my ($status, $passed, $failed) = run_test($tools, "$output/unchanged", $option{products}, "$output/unchanged.log");
    write_file("$output/unchanged.json",
        $encoder->encode({ exit_status => $status, passed => $passed, failed => $failed }));
    if ($status != 0 || @$failed || !@$passed) {
        print "unchanged tools: exit $status, " . scalar(@$failed) . " failed; no row was run\n";
        return $EXIT_FAILED;
    }
    my %known = map { $_ => 1 } @$passed;
    printf "unchanged tools: %d checks passed\n", scalar @$passed;

    my $wrong = 0;
    for my $row (@{ $table->{mutations} }) {
        my $id = $row->{id};
        my @expected = sort { $a cmp $b } @{ $row->{intended} }, @{ $row->{also} };
        my @unknown = grep { !$known{$_} } @expected;
        die "row $id names a check that the test does not have: @unknown\n" if @unknown;
        mkdir "$output/$id" or die "cannot create $output/$id: $!\n";
        copy_tools($tools, "$output/$id/tools");
        my $file = "$output/$id/tools/$row->{file}";
        my $before = content_of($file);
        my $count = () = $before =~ /\Q$row->{old}\E/g;
        die "row $id: the old text occurs $count times in $row->{file}\n" unless $count == 1;
        (my $after = $before) =~ s/\Q$row->{old}\E/$row->{new}/;
        die "row $id: the change leaves $row->{file} as it was\n" if $after eq $before;
        write_file($file, $after);
        my $hash = sha256_of($file);

        my ($exit, undef, $fails) = run_test("$output/$id/tools", "$output/$id/run", $option{products},
            "$output/$id/test.log");
        my @actual = sort { $a cmp $b } @$fails;
        my $read = sha256_of($file);
        my $match = "@actual" eq "@expected" && $read eq $hash ? 1 : 0;
        $wrong++ unless $match;
        write_file("$output/$id/result.json", $encoder->encode({ id => $id, file => $row->{file},
            unchanged_sha256 => Digest::SHA::sha256_hex($before), mutated_sha256 => $hash, sha256_after_run => $read,
            exit_status => $exit, failed => \@actual, expected => \@expected,
            as_expected => $match ? JSON::PP::true : JSON::PP::false }));
        printf "%s %s exit=%d failed=[%s] expected=[%s]\n", $match ? 'KILLED' : 'DIFFERENT', $id, $exit,
            join(' ', @actual), join(' ', @expected);
    }
    printf "%d rows, %d not as expected\n", scalar @{ $table->{mutations} }, $wrong;
    return $wrong ? $EXIT_FAILED : 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "run_mutations.pl: $error";
    $status = $EXIT_USAGE;
};
exit $status;

__END__

=head1 NAME

run_mutations.pl - run the test of the performance tools on changed copies of the tools

=head1 SYNOPSIS

run_mutations.pl --output NEW_DIRECTORY [--products DIRECTORY] [--tools DIRECTORY] [--table FILE]

=head1 OPTIONS

=over 4

=item --output NEW_DIRECTORY

Receives C<unchanged.log>, C<unchanged.json> and, for each row, a directory with the changed copy of the tools, the
output of the test and C<result.json>.

=item --products DIRECTORY

The directory of C<snmp3NativeAgent>, passed to C<test_tools.bash>.

=item --tools DIRECTORY

The tools to copy, C<docs/snmp-performance/tools> of the tree when not given.

=item --table FILE

The mutation table, C<mutations/tools.json> beside this program when not given. A row holds C<id>, C<file>, C<old>,
C<new>, C<intended> and C<also>.

=back

=head1 EXIT STATUS

0 when the unchanged tools passed and every row failed exactly the checks it names; 1 when the unchanged tools
failed a check or a row differed; 2 for a command line error or a row that could not be applied.

=cut
