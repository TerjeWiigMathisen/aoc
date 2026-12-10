#!perl -w
use strict;
use Time::HiRes qw (time);
use English;
use List::PriorityQueue;
use Array::Heap::ModifiablePriorityQueue;

my $part1 = 1;
my $part2 = 1;

my $start = time;

my @lines = ();

while (<>) {
	chomp;
	push(@lines, $_);
}
my $all = join("\n",@lines);
my @maps = split(/\n\n/, $all);

#part1
my @steps = ();
my @steps2 = ();
my %seen = ();
foreach (@maps) {
	printf("Trying\n%s\n", $_);
	my @grid = split(/\n/, $_);
	my $steps_in_grid = 0;
	my @robots = ();
	my @shelters = ();
	%seen = ();
	for (my $y = 0; $y < scalar(@grid); $y++) {
		my $x = -1;
		while (($x = index($grid[$y],'@',$x+1)) >= 0) {
			printf("Found a robot at ($x, $y)\n");
			push(@robots,"$x,$y");
			#my $steps = bfs($x,$y, @grid);
			#printf(" - $steps\n");
			#$steps_in_grid += $steps;
		}
		$x = -1;
		while (($x = index($grid[$y],'S',$x+1)) >= 0) {
			printf("Found a shelter at ($x, $y)");
			push(@shelters,"$x,$y");
			my $steps = bfsrev($x,$y, @grid);
			$steps_in_grid += $steps;
			printf(" - $steps in reverse\n");
		}
	}
	push(@steps, $steps_in_grid);
	my $steps2 = dfs2(join(";",@robots), @grid);
	printf("All in shelters in %d moves\n",$steps2);
	push(@steps2, $steps2);
}

foreach (@steps) { $part1 *= $_; }
foreach (@steps2) { $part2 *= $_; }

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);

sub bfsrev
{
	my ($x,$y,@grid) = @_;
	my $pq = new List::PriorityQueue;
	$pq->insert("$x\t$y\t0", 0);
	my $best = 1e38;
	while (my $key = $pq->pop()) {
		my ($x,$y,$len) = split(/\t/,$key);
		next if (defined($seen{"$x,$y"}));
		$seen{"$x,$y"} = $len;
		my $c = substr($grid[$y],$x,1);
		next if ($c eq '#');
		if ($c eq '@') {
			$best = $len;
		}

		$len++;
		$pq->insert(sprintf("%d\t%d\t%d",$x+1,$y,$len), $len);
		$pq->insert(sprintf("%d\t%d\t%d",$x-1,$y,$len), $len);
		$pq->insert(sprintf("%d\t%d\t%d",$x,$y+1,$len), $len);
		$pq->insert(sprintf("%d\t%d\t%d",$x,$y-1,$len), $len);
	}
	return $best;
}

sub dfs2
{
	my ($robots,@grid) = @_;
	my $pq = new Array::Heap::ModifiablePriorityQueue;
	$pq->add("$robots\t0",0);
	my %seenrobots = ();
	my $best = 1e38;
	while (my $key = $pq->get()) {
#		printf("%s\n",$key);
		my ($robots, $len) = split(/\t/, $key);
		#next if ($seenrobots{$robots} && $seenrobots{$robots} <= $len); # Seen this config before?
		#$seenrobots{$robots} = $len;
		my @robots = split(/;/,$robots);
		my $found = 0;
		foreach (@robots) {
			my ($x,$y) = split(/,/);
			if (substr($grid[$y],$x,1) eq 'S') {
				$found++;
			}
		}
		if ($found >= scalar(@robots)) {
			if ($len < $best) {
				$best = $len;
				printf("New best = $best\r");
			}
		}
		$len++;
		foreach ([1,0],[-1,0],[0,1],[0,-1]) {
			my ($dx,$dy) = @{$_};
			my @nextpos = ();
			my $dist_to_target = 0;
			my $sum_dist = 0;
			foreach (@robots) {
				my ($x,$y) = split(/,/);
				my ($nx,$ny) = ($x+$dx,$y+$dy);
				my $c = substr($grid[$ny],$nx,1);
				if ($c eq '#') {
					($nx,$ny) = ($x,$y); # Could not move!
				}
				my $d = $seen{"$nx,$ny"};
				die("Missing cell $nx,$ny") unless (defined($d));
				$dist_to_target = $d if ($d > $dist_to_target);
				$sum_dist += $d;
				push(@nextpos, "$nx,$ny");
			}
			if ($len+$dist_to_target >= $best) {
				#printf("len: $len, dist: $dist_to_target, best: $best\r");
				next;
			}
			$pq->add(sprintf("%s\t%d",join(";",@nextpos),"\t$len"), $len+$dist_to_target); #*1000+$sum_dist);
		}
	}
	return $best;
}

