#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Input qw(get_lines);
use Advent::Utils::Problem qw(submit);

use List::AllUtils qw(:all);
use POSIX qw(floor);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day5';
$file = "inputs/day5-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;

my @lines = get_lines($fh);
my @buttons = split " ", $lines[0];

my @q = ([0, 0]);
my $seen = {};
while (@q) {
    my $head = shift @q;
    my ($presses, $num) = @$head;
    next if $seen->{$num};
    $seen->{$num} = 1;

    for my $b (@buttons) {
        my $res = press($b, $num);

        if ($res <= 9999) {
            push @q, [$presses + 1, $res];
        }
    }
}

$total = sum keys %$seen;

sub press {
    my ($b, $num) = @_;

    my ($inner) = $b =~ /\[(.*)\]/;
    if (my ($i) = $inner =~ /^(\d)$/) {
        return $num * 10 + $i;
    } elsif (($i) = $inner =~ /^\*(\d)$/) {
        return $num * $i;
    } elsif (($i) = $inner =~ /^\/(\d)$/) {
        return int($num / $i);
    } elsif (my @is = $inner =~ /^(\d)->(\d)$/) {
        my ($a, $b) = @is;
        return int($num =~ s/$a/$b/gr);
    } elsif ($b =~ /oct/) {
        return sprintf "%o", $num;
    } elsif ($b =~ /bksp/) {
        return floor($num / 10);
    } else {
        die "Can't get here";
    }
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
