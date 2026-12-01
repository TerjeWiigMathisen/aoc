#!perl -w
use strict;
use Time::HiRes qw (time);
use English;

my $part1 = 0;
my $part2 = 0;

my $start = time;

my @lines = ();

my %counts = ();

while (<>) {
	chomp;
	push(@lines, $_);
	$counts{$_}++;
}

my @counts = sort {$counts{$a} <=> $counts{$b}} (keys %counts);

$part1 = $counts[-1]*$counts[-2]*$counts[-3];
$part2 = $counts[0]*$counts[1]*$counts[2];

my $large = (sort {$b <=> $a} (keys %counts))[0];

#part1

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
printf("largest $large\n");
