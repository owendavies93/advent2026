#!/usr/bin/env perl
use Mojo::Base -strict;

use lib '../cheatsheet/lib';

use Advent::Utils::Problem qw(submit);

use List::AllUtils qw(first);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day6';
$file = "inputs/day6-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $edges = {};
while (<$fh>) {
    chomp;
    my ($from, $to) = split '-';
    my @tos = split ',', $to;

    for my $t (@tos) {
        $edges->{$from}->{$t} = 1;
        $edges->{$t}->{$from} = 1;
    }
}

my $width = sqrt(scalar keys %$edges);
my $height = $width;

my $used = {};
my @grid;
my $pos;
my $target;
if ($file =~ /test/) {
    $pos = {1 => [11, 20], 2 => [10, 22], 3 => [12, 20]};
    $target = 7;
} else {
    $pos = {1 => [47, 30], 2 => [29, 59], 3 => [56, 35]};
    $target = 2026;
}

my $corner = first { scalar keys %{$edges->{$_}} == 2 } keys %$edges;
place(0, 0, $corner);

for (my $x = 1; $x < $width; $x++) {
    my @adjs = keys %{$edges->{$grid[$x - 1]}};
    my $next = first { !$used->{$_} && scalar keys %{$edges->{$_}} < 4 } @adjs;
    place(0, $x, $next);
}

for (my $y = 1; $y < $height; $y++) {
    my @adjs = keys %{$edges->{$grid[($y - 1) * $width]}};
    my $next = first { !$used->{$_} } @adjs;
    place($y, 0, $next);

    for (my $x = 1; $x < $width; $x++) {
        my @above = keys %{$edges->{$grid[($y - 1) * $width + $x]}};
        my $left = $grid[$y * $width + $x - 1];
        my $next = first { !$used->{$_} && $edges->{$left}->{$_} } @above;
        place($y, $x, $next);
    }
}

sub place {
    my ($y, $x, $id) = @_;
    $grid[$y * $width + $x] = $id;
    $used->{$id} = 1;
}

my $grid_pos = {};
for (my $i = 0; $i < scalar @grid; $i++) {
    my $id = $grid[$i];

    if ($id < 4 || $id == $target) {
        $grid_pos->{$id} = [$i % $width, int($i / $width)];
    }
}

my $from = {};
my $to = {};
my @ids = keys %$pos;
push @ids, $target;

for my $id (@ids) {
    if ($id != $target) {
        $to->{$id} = [$pos->{$id}[0] - $pos->{1}[0], $pos->{$id}[1] - $pos->{1}[1]];
    }

    $from->{$id} = [$grid_pos->{$id}[0] - $grid_pos->{1}[0], $grid_pos->{$id}[1] - $grid_pos->{1}[1]];
}

if (abs($from->{2}[0]) == abs($to->{2}[1])) {
    for my $id (keys %$from) {
        my ($x, $y) = @{$from->{$id}};
        $from->{$id} = [$y, $x];
    }
}

for my $dim (0, 1) {
    next unless $from->{2}[$dim] == -$to->{2}[$dim];

    for my $id (keys %$from) {
        $from->{$id}[$dim] *= -1;
    }
}

my $x = $from->{$target}[0] + $pos->{1}[0];
my $y = $from->{$target}[1] + $pos->{1}[1];
my $res = "$x,$y";

if ($file =~ /test/) {
    say $res;
} else {
    submit($res);
}
