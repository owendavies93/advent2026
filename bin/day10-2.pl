#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Dijkstra;
use Advent::Grid::Dense;
use Advent::Utils::Input qw(get_nonempty_groups);
use Advent::Utils::Problem qw(submit);

use List::AllUtils qw(:all);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day10';
$file = "inputs/day10-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;

my @grids = get_nonempty_groups($fh);
my $layouts;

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

    my $layout_ids = {};
    $layouts = [];
    my @start_state;
    for my $sg (@subgrids) {
        my $width = length $sg->[0];
        my $height = scalar @$sg;
        my $str = join '', @$sg;

        my $id = $layout_ids->{$str};
        if (!defined $id) {
            $id = scalar @$layouts;
            $layout_ids->{$str} = $id;

            my @arr = split '', $str;
            my $g = Advent::Grid::Dense::Walled->new({
                grid => \@arr, 
                width => $width,
            });

            my $end = ($height - 2) * $width + $width - 2;

            my $d = Advent::Dijkstra->new;
            my $dists = $d->get_distances({
                start => $end,
                edge_list => $g->edge_list(1),
            });

            my $moves = [];
            for my $delta (1, -1, $width, -$width) {
                my @dir_moves;
                for (my $i = 0; $i < scalar @arr; $i++) {
                    push @dir_moves, $g->move_from_index($i, $delta);
                }
                push @$moves, \@dir_moves;
            }

            push @$layouts, {
                end => $end,
                dists => $dists,
                moves => $moves,
            };
        }

        my $start = $width + 1;
        push @start_state, "$id:$start";
    }

    my $d = Advent::Dijkstra->new;
    my $subtotal = $d->get_shortest_path_length({
        start => to_key(@start_state),
        neighbours_func => \&neighbours,
        end_func => \&at_end,
        heuristic => \&heuristic,
    });

    if ($total == 0) {
        $total += $subtotal;
    } else {
        $total *= $subtotal;
    }
}

sub to_key {
    return join ',', sort {$a cmp $b} uniq @_;
}

sub from_key {
    my $key = shift;
    return map { [split /:/] } split /,/, $key;
}

sub neighbours {
    my $state = shift;

    my @robots = from_key($state);
    my $ns = {};
    for my $dir (0 .. 3) {
        my @next;
        for my $r (@robots) {
            my ($id, $pos) = @$r;
            push @next, "$id:" . $layouts->[$id]{moves}[$dir][$pos];
        }
        $ns->{to_key(@next)} = 1;
    }

    return $ns;
}

sub at_end {
    my $state = shift;
    return all { $_->[1] == $layouts->[$_->[0]]{end} } from_key($state);
}

sub heuristic {
    my $state = shift;
    return max map { $layouts->[$_->[0]]{dists}{$_->[1]} } from_key($state);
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

sub move_from_index {
    my ($self, $i, $delta) = @_;

    return $i if $self->get_at_index($i) eq '#';
    return $self->get_at_index($i + $delta) eq '#' ? $i : $i + $delta;
}
