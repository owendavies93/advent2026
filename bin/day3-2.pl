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

        for (my $b = $y; $b < $height; $b++) {
            for (my $a = $x + 1; $a < $width; $a++) {
                my $j = $b * $width + $a;

                next unless $grid->[$j] eq '#'; 

                my $dx = $a - $x;
                my $dy = $b - $y;

                my $lcx = $x - $dy;
                my $lcy = $y + $dx;
                my $rcx = $a - $dy;
                my $rcy = $b + $dx;

                next if $lcx < 0 || $lcy < 0 || $lcx >= $width || $lcy >= $height;
                next if $rcx < 0 || $rcy < 0 || $rcx >= $width || $rcy >= $height;

                my $lci = $lcy * $width + $lcx;
                my $rci = $rcy * $width + $rcx;

                if ($grid->[$lci] eq '#' && $grid->[$rci] eq '#') {
                    $total++;
                }
            }
        }
    }
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
