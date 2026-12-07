#!/usr/bin/env perl
use Mojo::Base -strict;

use lib "../cheatsheet/lib";

use Advent::Utils::Problem qw(submit);

my $file = defined $ARGV[0] ? $ARGV[0] : 'inputs/day7';
$file = "inputs/day7-$file" if $file =~ /test/;
open(my $fh, '<', $file) or die $!;
my $total = 0;
my $cmds = {};
while (<$fh>) {
    chomp;
    my ($loc, $rest) = split /\sis\s/;

    if ($rest =~ /at/) {
        my ($x, $y) = $rest =~ /at\s(\d+),(\d+)/;
        $cmds->{$loc} = { x => $x, y => $y };
    } elsif ($rest =~ /from/) {
        my ($x, $y, $from) = $rest =~ /([+-]\d+),([+-]\d+)\sfrom\s(.+)/;
        $cmds->{$loc} = { from => $from, x => $x, y => $y };
    } elsif ($rest =~ /between/) {
        my ($a, $b) = $rest =~ /between\s(.+)\sand\s(.+)/;
        $cmds->{$loc} = { a => $a, b => $b };
    }
}

my ($x, $y) = find('SHOVEL');
$total = "$x,$y";

sub find {
    my $loc = shift;
    my $cmd = $cmds->{$loc};
    if ($cmd->{from}) {
        my $x = $cmd->{x};
        my $y = $cmd->{y};
        my ($fromx, $fromy) = find($cmd->{from});
        return ($x + $fromx, $y + $fromy);
    } elsif ($cmd->{a}) {
        my $a = $cmd->{a};
        my $b = $cmd->{b};
        my ($ax, $ay) = find($cmd->{a});
        my ($bx, $by) = find($cmd->{b});
        return (($ax + $bx) / 2, ($ay + $by) / 2);
    } else {
        return ($cmd->{x}, $cmd->{y});
    }

    die "can't get here";
}

if ($file !~ /test/) {
    submit($total);
} else {
    say $total;
}
