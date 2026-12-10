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

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
