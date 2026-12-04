#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day4';
$file = "inputs/day4-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;

my $input;
while (<$fh>) {
    chomp;
    $input .= $_;
}

my $len = length $input;
OUTER:
for (my $i = 1; $i < $len; $i++) {
    my @test = split "", substr $input, 0, $i;

    for (my $j = $i; $j < $len; $j++) {
        my $c = substr $input, $j, 1;

        next if $c eq "?";

        my $j_pos = $j % $i;

        if ($test[$j_pos] eq "?") {
            $test[$j_pos] = $c;
            next;
        }

        next OUTER unless $c eq $test[$j_pos];
    }

    $total = $i;
    last;
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
