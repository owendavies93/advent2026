#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Input qw(get_lines);
use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day8';
$file = "inputs/day8-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;

my ($seed, $start, $length) = get_lines($fh);
my ($s) = $seed =~ /Seed:\s(.+)/;
my ($st) = $start =~ /start:\s(\d+)/;
my ($len) = $length =~ /length:\s(\d+)/;

my $goal = $st + $len;

my $n = 1;
while (length $s < $goal) {
    my $sub = substr $s, $n - 1, $n;
    my $rev = reverse $sub;
    $s .= $rev;
    $n++;
}

my $ans = substr $s, $st - 1, $len;

if ($file !~ /test/) {
    submit($ans);
} else {
    say $ans;
}
