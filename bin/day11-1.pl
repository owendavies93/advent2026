#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day11';
$file = "inputs/day11-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 2026;
while (<$fh>) {
    chomp;
    s/acc/\$total/g;
    eval;
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
