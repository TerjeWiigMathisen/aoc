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
my $prog = $lines[0];
$prog =~ tr/roygbv/012345/;

my $pos = 0;
my $group = 0;
my @prog = split(//,$prog);
my @cnt = (0,0,0,0,0,0);
foreach (@prog) {
	$cnt[$_]++;
	do {
		$pos += 1;
		if ($pos > 5) {
			$pos = 0;
			$group += 6;
		}
	} until ($pos == $_);
}

my $steps = scalar(@prog);

$part1 = $group + $pos;

$pos = 0; $group = 0;

while ($steps) {
	$group += 6 * $cnt[$pos];
	$steps -= $cnt[$pos];
	$cnt[$pos] = 0;
	for (my $step = 5; $step > 0; $step--) {
		my $npos = $pos+$step;
		my $ngroup = $group;
		if ($npos > 5) {
			$npos -= 6;
			$ngroup += 6;
		}
		if ($cnt[$npos] > 0) {
			$pos = $npos;
			$group = $ngroup;
			$cnt[$pos]--;
			$steps--;
			last;
#			last if ($cnt[$pos]);
		}
	}
}

$part2 = $group + $pos;   

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
