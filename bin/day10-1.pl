#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Dijkstra;
use Advent::Grid::Dense;
use Advent::Utils::Input qw(get_nonempty_groups);
use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day10';
$file = "inputs/day10-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;

my @grids = get_nonempty_groups($fh);

for my $grid (@grids) {
    my @split_is;
    my $pen_row = $grid->[-2];
    for (my $x = 0; $x < length $pen_row; $x++) {
        push @split_is, $x if substr($pen_row, $x, 1) eq 'S';
    }

    my @subgrids;
    for my $row (@$grid) {
        for (my $i = 0; $i < scalar @split_is; $i++) {
            my $split_i = $split_is[$i];
            my $last_i = $i == 0 ? -1 : $split_is[$i - 1];
            my $diff = $split_i - $last_i;
            push @{$subgrids[$i]}, substr $row, $last_i + 1, $diff + 1;
        }
    }

    my $subtotal = 0;
    for my $sg (@subgrids) {
        my $width = length $sg->[0];
        my $height = scalar @$sg;
        my $str = join '', @$sg;
        my @arr = split '', $str;
        my $g = Advent::Grid::Dense::Walled->new({
            grid => \@arr, 
            width => $width,
        });

        my $es = $g->edge_list(1);

        my $start = $width + 1;
        my $end = ($height - 2) * $width + $width - 2;

        my $d = Advent::Dijkstra->new;
        my $l = $d->get_shortest_path_length({
            start => $start,
            end => $end,
            edge_list => $es,
        });

        $subtotal += $l;
    }

    if ($total == 0) {
        $total += $subtotal;
    } else {
        $total *= $subtotal;
    }
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}

package Advent::Grid::Dense::Walled;

use Mojo::Base 'Advent::Grid::Dense';

sub neighbours_from_index {
    my ($self, $i) = @_;

    return () if $i < $self->{width} || $i % $self->{width} == 0 || 
                    $i % $self->{width} == $self->{width} - 1 ||
                    $i > scalar @{$self->{grid}} - $self->{width};

    my @adjs = ($i + 1, $i - 1, $i + $self->{width}, $i - $self->{width});
    return grep { $self->get_at_index($_) ne '#' } @adjs;
}
