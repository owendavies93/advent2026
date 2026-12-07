#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day7';
$file = "inputs/day7-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;
my $cmds = {};
my @eqs;
while (<$fh>) {
    chomp;
    my ($loc, $rest) = split /\sis\s/;
    $cmds->{$loc} = 1;

    if ($rest =~ /at/) {
        my ($x, $y) = $rest =~ /at\s(\d+),(\d+)/;
        push @eqs, "x$loc == $x", "y$loc == $y";
    } elsif ($rest =~ /from/) {
        my ($x, $y, $from) = $rest =~ /([+-]\d+),([+-]\d+)\sfrom\s(.+)/;
        $cmds->{$from} = 1;
        push @eqs, "x$loc == x$from + ($x)", "y$loc == y$from + ($y)";
    } elsif ($rest =~ /between/) {
        my ($a, $b) = $rest =~ /between\s(.+)\sand\s(.+)/;
        $cmds->{$a} = 1;
        $cmds->{$b} = 1;
        push @eqs, "2 x$loc == x$a + x$b", "2 y$loc == y$a + y$b";
    }
}

my $cons = join ",\n", @eqs;
my $cmdstring = '{' . (join ', ', map { ("x$_", "y$_") } sort keys %$cmds) . '}';

my $func = qq(
{xX, yX} /. First[
    Solve[
        {
         $cons
        },
        $cmdstring
    ]
]
);

my $soln = `wolframscript -code "$func"`;
my ($x, $y) = $soln =~ /(-?\d+),\s(-?\d+)/;
$total = "$x,$y";

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
