#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Grid::Utils qw(d4);
use Advent::Utils::Input qw(get_nonempty_groups);
use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day12';
$file = "inputs/day12-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;
my $rec_rooms = {};
my $mun_rooms = {};

my @gs = get_nonempty_groups($fh);

my $width = length $gs[1][0];
my $maxx = $width - 1;
my $maxy = scalar @{$gs[1]} - 1; 

for (my $i = 0; $i < scalar @gs; $i+=3) {
    my $n = $gs[$i];
    my $r = $gs[$i+1];
    my $m = $gs[$i+2];
    
    my ($name) = $n->[0] =~ /Room \"(\w+)\"/;
    my $rec = [ split('', join '', @$r) ];
    my $mun = [ split('', join '', @$m) ];

    $rec_rooms->{$name} = $rec;
    $mun_rooms->{$name} = $mun;
}

my $mun_path_lengths = {};
for my $k (keys %$mun_rooms) {
    for my $s (0..3) {
        my $se = $s + 1;
        for my $e ($se..3) {
            my $len = mun_path($mun_rooms->{$k}, $s, $e);

            if ($len > 0) {
                $mun_path_lengths->{$k}->{$s}->{$e} = $len;
                $mun_path_lengths->{$k}->{$e}->{$s} = $len;
            }
        }
    }
}

for (0..8) {
    my $rec_path_lengths = {};
    for my $k (keys %$rec_rooms) {
        for my $s (0..3) {
            my $se = $s + 1;
            for my $e ($se..3) {
                my $len = rec_path($rec_rooms->{$k}, $s, $e);

                if ($len > 0) {
                    $rec_path_lengths->{$k}->{$s}->{$e} = $len;
                    $rec_path_lengths->{$k}->{$e}->{$s} = $len;
                }
            }
        }
    }

    $mun_path_lengths = $rec_path_lengths;
}

$total = $mun_path_lengths->{T}->{0}->{1};

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}

sub get_door {
    my $d = shift;
    my $ds = (d4())[$d];
    my ($dx, $dy) = @$ds;

    if ($dx == -1 && $dy == 0) {
        return (0, $maxy / 2);
    } elsif ($dx == 1 && $dy == 0) {
        return ($maxx, $maxy / 2);
    } elsif ($dx == 0 && $dy == -1) {
        return ($maxx / 2, 0);
    } elsif ($dx == 0 && $dy == 1) {
        return ($maxx / 2, $maxy);
    }

    die "Can't get here - $dx, $dy ($d)";
}

sub mun_path {
    my ($map, $start, $end) = @_;

    my ($sx, $sy) = get_door($start);
    my ($ex, $ey) = get_door($end);

    my $seen = {};
    my @q;
    push @q, ([0, $sx, $sy]);

    while (@q) {
        my $c = shift @q;
        my ($dist, $x, $y) = @$c;

        if ($x == $ex && $y == $ey) {
            return $dist;
        }

        for my $d (d4()) {
            my ($dx, $dy) = @$d;
            my $nx = $x + $dx;
            my $ny = $y + $dy;

            if ($nx >= 0 && $nx <= $maxx &&
                $ny >= 0 && $ny <= $maxy &&
                !defined $seen->{$nx,$ny} &&
                $map->[$ny * $width + $nx] eq '.') {
                $seen->{$nx,$ny} = 1;
                push @q, [$dist + 1, $nx, $ny];
            }
        }
    }

    return -1;
}

sub rec_path {
    my ($map, $start, $end) = @_;

    my ($sx, $sy) = get_door($start);
    my ($ex, $ey) = get_door($end);

    my $seen = {};
    my @q;
    push @q, ([0, $start, $sx, $sy]);
    
    while (@q) {
        my $c = shift @q;
        my ($dist, $dir, $x, $y) = @$c;

        if ($x == $ex && $y == $ey) {
            my $i = $y * $width + $x;
            my $len = $mun_path_lengths->{$map->[$i]}->{$dir}->{$end};
            return $dist + $len if defined $len;
        }

        for my $d (0..3) {
            my $ds = (d4())[$d];
            my ($dx, $dy) = @$ds;
            my $nx = $x + $dx;
            my $ny = $y + $dy;
            my $nd = next_dir($d);

            if ($nx >= 0 && $nx <= $maxx &&
                $ny >= 0 && $ny <= $maxy &&
                !$seen->{$nx,$ny,$nd}) {
                $seen->{$nx,$ny,$nd} = 1;

                my $i = $y * $width + $x;
                my $len = $mun_path_lengths->{$map->[$i]}->{$dir}->{$d};

                if (defined $len) {
                    push @q, [$dist + $len + 1, $nd, $nx, $ny];
                }
            }
        }
    }

    return -1;
}

sub next_dir {
    my $d = shift;

    return 1 if $d == 0; 
    return 0 if $d == 1;
    return 3 if $d == 2;
    return 2 if $d == 3;
}

