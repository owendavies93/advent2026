#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Problem qw(submit);

use List::AllUtils qw(:all);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day11';
$file = "inputs/day11-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;
my @insts;
while (<$fh>) {
    chomp;
    
    my ($op, $cond) = split /\sif\s/;
    my ($o) = $op =~ /\s([+-])\s/;
    my ($val) = $op =~ /(-?\d+)/;

    my $inst = { op => $o, val => $val };

    if (defined $cond) {
        my ($cond_val) = $cond =~ /(-?\d+)/;
        my ($cond_op) = $cond =~ /([<>])/;
        $inst->{cond_val} = $cond_val;
        $inst->{cond_op} = $cond_op;
    }

    push @insts, $inst;
}

my @ranges = ([2026, 2026]);

for my $inst (reverse @insts) {
    my @next_ranges;

    for my $r (@ranges) {
        my $low = $r->[0];
        my $high = $r->[1];

        my ($inv_low, $inv_high);
        if ($inst->{op} eq '+') {
            $inv_low = $low - $inst->{val};
            $inv_high = $high - $inst->{val};
        } else {
            $inv_low = $inst->{val} - $high;
            $inv_high = $inst->{val} - $low;
        }

        if (!defined $inst->{cond_op}) {
            push @next_ranges, [$inv_low, $inv_high];
        } else {
            my ($tmp_lo, $tmp_hi) = ($inv_low, $inv_high);
            if ($inst->{cond_op} eq '>') {
                $tmp_lo = max($tmp_lo, $inst->{cond_val} + 1);
            } else {
                $tmp_hi = min($tmp_hi, $inst->{cond_val} - 1);
            }
            push @next_ranges, [$tmp_lo, $tmp_hi] if $tmp_lo <= $tmp_hi;

            ($tmp_lo, $tmp_hi) = ($low, $high);
            if ($inst->{cond_op} eq '>') {
                $tmp_hi = min($tmp_hi, $inst->{cond_val});
            } else {
                $tmp_lo = max($tmp_lo, $inst->{cond_val});
            }
            push @next_ranges, [$tmp_lo, $tmp_hi] if $tmp_lo <= $tmp_hi;
        }
    }

    @ranges = sort { $a->[0] <=> $b->[0] } @next_ranges;

    my @merged = $ranges[0];
    for (my $i = 1; $i < scalar @ranges; $i++) {
        my $r = $ranges[$i];
        if ($r->[0] <= $merged[-1][1] + 1) {
            $merged[-1][1] = max($merged[-1][1], $r->[1]);
        } else {
            push @merged, [@$r];
        }
    }
    @ranges = @merged;
}

for my $r (@ranges) {
    $total += ($r->[1] - $r->[0] + 1);
}

if ($file =~ /test/) {
    say $total;
} else {
    submit($total);
}

