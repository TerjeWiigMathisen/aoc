#!perl -w
use strict;
use Time::HiRes qw (time);
use English;

my $part1 = 0;
my $part2 = 0;

my $start = time;

my @lines = ();

while (<>) {
	chomp;
	push(@lines, $_);
}

#part1

my $H = scalar(@lines);
my $W = length($lines[0]);
for (my $y = 0; $y < $H-1; $y++) {
	for (my $x = 0; $x < $W-1; $x++) {
		next unless (substr($lines[$y],$x,1) eq '#');
		for (my $i = 1; $y+$i < $H && $x+$i < $W; $i++) {
			next unless (substr($lines[$y],$x+$i,1) eq '#');
			next unless (substr($lines[$y+$i],$x,1) eq '#');
			next unless (substr($lines[$y+$i],$x+$i,1) eq '#');
			$part1++;
		}
	}
}

$part2 = $part1;
for (my $y = 0; $y < $H-1; $y++) {
	for (my $x = 0; $x < $W-1; $x++) {
		next unless (substr($lines[$y],$x,1) eq '#'); # Top corner
		for (my $dx = 1; $dx < $W-$x; $dx++) {
			last unless ($y+$dx < $H);
			for (my $dy = 1; $dy < $H-$y-$dx; $dy++) {
				next unless ($x>=$dy);
				next unless (substr($lines[$y+$dy],$x+$dx,1) eq '#');
				next unless (substr($lines[$y+$dx],$x-$dy,1) eq '#');
				next unless (substr($lines[$y+$dx+$dy],$x+$dx-$dy,1) eq '#');
				$part2++;
			}
		}
	}
}


my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
