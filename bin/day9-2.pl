#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Grid::Utils qw(get_grid); 
use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day9';
$file = "inputs/day9-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;

my ($grid, $width, $height) = get_grid($fh);

my $traces = 0;
for (my $y = 0; $y < $height; $y++) {
    for (my $x = 0; $x < $width; $x++) {
        my $c = $grid->[$y * $width + $x];
        $traces++ if $c ne '#';
    }
}

my $done = 0;
while (!$done) {
    $done = 1;
    for (my $y = 0; $y < $height; $y++) {
        for (my $x = 0; $x < $width; $x++) {

            my $i = $y * $width + $x;

            if ($grid->[$i] eq '.') {
                my $up = can_go_up($x, $y);
                my $down = can_go_down($x, $y);
                my $left = can_go_left($x, $y);
                my $right = can_go_right($x, $y);

                if ($up == 1) {
                    $left = 0 if bad_loop($x, $y, 0, -1, -1, 0);
                    $right = 0 if bad_loop($x, $y, 0, -1, 1, 0);
                    $down = 0 if bad_loop($x, $y, 0, -1, 0, 1);
                }

                if ($down == 1) {
                    $up = 0 if bad_loop($x, $y, 0, 1, 0, -1);
                    $left = 0 if bad_loop($x, $y, 0, 1, -1, 0);
                    $right = 0 if bad_loop($x, $y, 0, 1, 1, 0);
                }

                if ($left == 1) {
                    $up = 0 if bad_loop($x, $y, -1, 0, 0, -1);
                    $right = 0 if bad_loop($x, $y, -1, 0, 1, 0);
                    $down = 0 if bad_loop($x, $y, -1, 0, 0, 1);
                }

                if ($right == 1) {
                    $up = 0 if bad_loop($x, $y, 1, 0, 0, -1);
                    $down = 0 if bad_loop($x, $y, 1, 0, 0, 1);
                    $left = 0 if bad_loop($x, $y, 1, 0, -1, 0);
                }

                if (($up == 1 && $down == 1) || ($left == 0 && $right == 0)) {
                    $grid->[$i] = '|';
                }

                if (($left == 1 && $right == 1) || ($up == 0 && $down == 0)) {
                    $grid->[$i] = '-';
                }

                if (($right == 1 && $down == 1) || ($up == 0 && $left == 0)) {
                    $grid->[$i] = 'F';
                } 

                if (($left == 1 && $down == 1) || ($up == 0 && $right == 0)) {
                    $grid->[$i] = '7';
                } 

                if (($right == 1 && $up == 1) || ($down == 0 && $left == 0)) {
                    $grid->[$i] = 'L';
                }

                if (($left == 1 && $up == 1) || ($down == 0 && $right == 0)) {
                    $grid->[$i] = 'J';
                }

                $done = 0 if $grid->[$i] ne '.';
            }
        }
    }
}

my $times = {
    '|' => 2,
    '-' => 3,
    'F' => 5,
    '7' => 7,
    'L' => 11,
    'J' => 13,
};

for (my $y = 0; $y < $height; $y++) {
    for (my $x = 0; $x < $width; $x++) {
        my $i = $y * $width + $x;

        next if $grid->[$i] eq '.' || $grid->[$i] eq '#';

        my $t = $times->{$grid->[$i]};
        $total += ($t * (1 + $y + ($x * 1000)));
    }
}

sub can_go_up {
    my ($x, $y) = @_;

    return 0 if $y == 0;

    my $last_i = ($y - 1) * $width + $x;
    if ($grid->[$last_i] =~ /[#\-LJ]/) {
        return 0;
    } elsif ($grid->[$last_i] =~ /[\|F7]/) {
        return 1;
    }

    return -1;
}

sub can_go_down {
    my ($x, $y) = @_;

    return 0 if $y == $height - 1;

    my $next_i = ($y + 1) * $width + $x;
    if ($grid->[$next_i] =~ /[#\-F7]/) {
        return 0;
    } elsif ($grid->[$next_i] =~ /[\|LJ]/) {
        return 1;
    }

    return -1;
}

sub can_go_left {
    my ($x, $y) = @_;

    return 0 if $x == 0;

    my $last_i = $y * $width + $x - 1;
    if ($grid->[$last_i] =~ /[#\|7J]/) {
        return 0;
    } elsif ($grid->[$last_i] =~ /[\-FL]/) {
        return 1;
    }

    return -1;
}

sub can_go_right {
    my ($x, $y) = @_;

    return 0 if $x == $width - 1;

    my $next_i = $y * $width + $x + 1;
    if ($grid->[$next_i] =~ /[#\|FL]/) {
        return 0;
    } elsif ($grid->[$next_i] =~ /[\-7J]/) {
        return 1;
    }

    return -1;
}

sub bad_loop {
    my ($x, $y, $dx, $dy, $dx2, $dy2) = @_;

    my $nx = $x + $dx;
    my $ny = $y + $dy;

    my $i = 2;

    while (1) {
        last if $nx == $x + $dx2 && $ny == $y + $dy2;

        my $c = $grid->[$ny * $width + $nx];
        
        last if $c eq '.';

        $i++;

        if ($c =~ /[\|LJ]/ && $dy != 1) {
            $dx = 0;
            $dy = -1;
        } elsif ($c =~ /[\|F7]/ && $dy != -1) {
            $dx = 0;
            $dy = 1;
        } elsif ($c =~ /[\-7J]/ && $dx != 1) {
            $dx = -1;
            $dy = 0;
        } elsif ($c =~ /[\-FL]/ && $dx != -1) {
            $dx = 1;
            $dy = 0;
        }

        $nx += $dx;
        $ny += $dy;
    }

    return $nx == $x + $dx2 && $ny == $y + $dy2 && $i < $traces;
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
