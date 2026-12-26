#!/usr/bin/env perl
# Checks the internal links and anchors of a book that mdBook built: every href and src of every page that does not
# leave the book must name a file of the output, and its anchor an id of that page.
use strict;
use warnings;
use File::Find ();
use Getopt::Long qw(GetOptionsFromArray);
use Pod::Usage;

my $EXIT_BROKEN = 1;
my $EXIT_USAGE = 2;
my $EXIT_NOTHING = 3;

# The bytes of a file.
sub content_of {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or die "cannot read $path: $!\n";
    local $/;
    my $content = <$in>;
    close($in) or die "cannot close $path: $!\n";
    return $content;
}

sub unescape_entities {
    my ($text) = @_;
    my %named = (amp => '&', lt => '<', gt => '>', quot => '"');
    $text =~ s/&(#x([0-9A-Fa-f]+)|#(\d+)|(amp|lt|gt|quot));/
        defined $2 ? chr hex $2 : defined $3 ? chr $3 : $named{$4}/ge;
    utf8::encode($text) if utf8::is_utf8($text);
    return $text;
}

sub unescape_percent {
    my ($text) = @_;
    $text =~ s/%([0-9A-Fa-f]{2})/chr hex $1/ge;
    return $text;
}

# The base, ids and links of a page, taken from its tags only: escaped markup in a code block is not a tag.
sub page_of {
    my ($path) = @_;
    my $text = content_of($path);
    $text =~ s/<!--.*?-->//gs;
    $text =~ s/(<script\b[^>]*>).*?(<\/script>)/$1$2/gsi;
    my %page = (base => undef, ids => {}, links => []);
    while ($text =~ /<([A-Za-z][A-Za-z0-9-]*)((?:[^<>"']|"[^"]*"|'[^']*')*)>/g) {
        my ($tag, $rest) = (lc $1, $2);
        while ($rest =~ /([A-Za-z_:][-A-Za-z0-9_:.]*)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"']+))/g) {
            my ($name, $value) = (lc $1, unescape_entities($2 // $3 // $4));
            if ($name eq 'id' || ($name eq 'name' && $tag eq 'a')) { $page{ids}{$value} = 1 }
            elsif ($tag eq 'base' && $name eq 'href') { $page{base} = $value }
            elsif ($name eq 'href' || $name eq 'src') { push @{ $page{links} }, $value }
        }
    }
    return \%page;
}

# The path below the root that a link names, undef when it leads above the root.
sub resolve {
    my ($from, $link) = @_;
    my @parts = $from eq '' ? () : split m{/}, $from;
    for my $part (split m{/}, $link, -1) {
        next if $part eq '' || $part eq '.';
        if ($part eq '..') {
            return undef unless @parts;
            pop @parts;
        }
        else { push @parts, $part }
    }
    return join '/', @parts;
}

sub main {
    my (@argv) = @_;
    my %option;
    my $parsed = GetOptionsFromArray(\@argv, \%option, 'help');
    if ($parsed && $option{help}) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1, -output => \*STDOUT);
        return 0;
    }
    if (!$parsed || @argv != 1 || !-d $argv[0]) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 0, -output => \*STDERR);
        return $EXIT_USAGE;
    }
    my $root = $argv[0] =~ s{/+\z}{}r;
    my @names;
    File::Find::find({ no_chdir => 1, wanted => sub {
        push @names, substr($File::Find::name, length($root) + 1) if -f && /\.html\z/;
    } }, $root);
    my %pages = map { $_ => page_of("$root/$_") } @names;

    my ($links, @broken) = (0);
    for my $name (sort { $a cmp $b } keys %pages) {
        my $page = $pages{$name};
        my $directory = $name =~ m{\A(.*)/} ? $1 : '';
        # A base is the address of the root of the book on its site.
        my $site = $page->{base};
        for my $link (@{ $page->{links} }) {
            next if $link =~ m{\A(?:[A-Za-z][A-Za-z0-9+.-]*:|//)};
            $links++;
            my ($path, $anchor) = split /#/, $link, 2;
            $path = unescape_percent(($path // '') =~ s/\?.*\z//sr);
            my $target;
            if ($path eq '') { $target = $name }
            elsif (defined $site && index($path, $site) == 0) { $target = resolve('', substr($path, length $site)) }
            elsif ($path =~ m{\A/}) { $target = undef }
            else { $target = resolve(defined $site ? '' : $directory, $path) }
            if (defined $target && -d "$root/$target") { $target = $target eq '' ? 'index.html' : "$target/index.html" }
            if (!defined $target || !-f "$root/$target") {
                push @broken, "$name: $link: missing file";
                next;
            }
            next unless defined $anchor && length $anchor && exists $pages{$target};
            push @broken, "$name: $link: missing anchor" unless $pages{$target}{ids}{ unescape_percent($anchor) };
        }
    }
    print "$_\n" for @broken;
    printf "%d pages, %d links, %d broken\n", scalar keys %pages, $links, scalar @broken;
    if (!%pages || !$links) {
        print "nothing was read\n";
        return $EXIT_NOTHING;
    }
    return @broken ? $EXIT_BROKEN : 0;
}

my $status;
eval {
    $status = main(@ARGV);
    defined $status or die "internal error: main returned no exit status\n";
    1;
} or do {
    my $error = $@;
    print STDERR "check_book.pl: $error";
    $status = $EXIT_USAGE;
};
exit $status;

__END__

=head1 NAME

check_book.pl - check the internal links and anchors of a built book

=head1 SYNOPSIS

check_book.pl DIRECTORY

=head1 DESCRIPTION

Reads every C<.html> page below DIRECTORY, the output of C<mdbook build>. A link with a scheme or a leading C<//>
leaves the book and is not followed. A page with a C<base> element resolves its links from DIRECTORY. Prints one line
for each broken link and a last line with the number of pages, of followed links and of broken links.

=head1 EXIT STATUS

0 when every link resolves, 1 when a link is broken, 2 for a command line or read error, 3 when no page or no link
was read.

=cut
