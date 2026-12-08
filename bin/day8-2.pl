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

my $start_plus = 100000000000000;
$st += $start_plus;

my $new_start = 1 + int(sqrt(2 * $st));
my $goal = $new_start * 2;
my $start_len = length $s;

my $n = 1;
while (length $s < $goal) {
    my $sub = substr $s, $n - 1, $n;
    my $rev = reverse $sub;
    $s .= $rev;
    $n++;
}

$s = reverse substr $s, $new_start - 1, $new_start;
my $index = $st - $new_start * ($new_start - 1) / 2 - $start_len;
my $ans = substr $s, $index - 1, $len;

if ($file !~ /test/) {
    submit($ans);
} else {
    say $ans;
}
