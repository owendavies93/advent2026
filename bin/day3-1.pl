#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Grid::Utils qw(get_grid); 
use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day3';
$file = "inputs/day3-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;

my ($grid, $width, $height) = get_grid($fh);

for (my $y = 0; $y < $height - 1; $y++) {
    for (my $x = 0; $x < $width - 1; $x++) {
        my $i = $y * $width + $x;

        next unless $grid->[$i] eq '#';

        for (my $a = $x + 1; $a < $width; $a++) {
            my $j = $y * $width + $a;

            next unless $grid->[$j] eq '#';

            my $dx = $a - $x;
            my $lcx = $x;
            my $lcy = $y + $dx;
            my $rcx = $a;
            my $rcy = $y + $dx;
            my $lci = $lcy * $width + $lcx;
            my $rci = $rcy * $width + $rcx;

            next unless $lci <= scalar @$grid && $rci <= scalar @$grid;

            if ($grid->[$lci] eq '#' && $grid->[$rci] eq '#') {
                $total++;
            }
        }
    }
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
