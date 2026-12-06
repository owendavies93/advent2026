#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day6';
$file = "inputs/day6-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;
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

my $best = 0;
my $i = 0;
while (scalar keys %$edges > 1) {
    my @to_delete;
    for my $n (keys %$edges) {
        my @ns = keys %{$edges->{$n}};

        if (scalar @ns < 4) {
            push @to_delete, $n;
        }
    }

    for my $d (@to_delete) {
        my @ns = keys %{$edges->{$d}};
        for my $n (@ns) {
            delete $edges->{$n}->{$d};
        }

        delete $edges->{$d};
    }
}

my @keys = keys %$edges;
$total = $keys[0];

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
