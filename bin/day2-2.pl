#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day2';
$file = "inputs/day2-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;
my @line;
my $waypoints = {
    'r' => 0,
    'o' => 1,
    'y' => 2,
    'g' => 3,
    'b' => 4,
    'v' => 5,
};
my $len = scalar keys %$waypoints;
while (<$fh>) {
    chomp;
    @line = split //;
}

@line = sort {
    my $i = $a eq 'r' ? 6 : $waypoints->{$a};
    my $j = $b eq 'r' ? 6 : $waypoints->{$b};
    $j <=> $i
} @line;

my $i = 0;
for my $l (@line) {
    my $j = $waypoints->{$l};

    if ($i > $j) {
        $total += ($len - $i + $j);
    } elsif ($i == $j) {
        $total += 6;
    } else {
        $total += $j - $i;
    }

    $i = $j;
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
