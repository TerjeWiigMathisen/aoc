#!perl -w
use strict;
use Time::HiRes qw (time);
use English;
use List::PriorityQueue;

my $part1 = 1;
my $part2 = 1;

$OUTPUT_AUTOFLUSH = 1;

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
foreach (@maps) {
	printf("Trying\n%s\n", $_);
	my @grid = split(/\n/, $_);
	my $steps_in_grid = 0;
	my @robots = ();
	for (my $y = 0; $y < scalar(@grid); $y++) {
		my $x = -1;
		while (($x = index($grid[$y],'@',$x+1)) >= 0) {
			printf("Found a robot at ($x, $y)");
			push(@robots,"$x,$y");
			my $steps = bfs2("$x,$y", @grid);
			printf(" - $steps\n");
			$steps_in_grid += $steps;
		}
	}
	push(@steps, $steps_in_grid);
	my $steps2 = bfs2track(join(";",@robots), @grid);
	printf("All in shelters in %d moves\n",$steps2);
	push(@steps2, $steps2);
}

foreach (@steps) { $part1 *= $_; }
foreach (@steps2) { $part2 *= $_; }

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);

sub bfs
{
	my ($x,$y,@grid) = @_;
	my $pq = new List::PriorityQueue;
	$pq->insert("$x\t$y\t0", 0);
	my %seen = ();
	while (my $key = $pq->pop()) {
		my ($x,$y,$len) = split(/\t/,$key);
		next if ($seen{$x,$y});
		$seen{"$x,$y"}++;
		my $c = substr($grid[$y],$x,1);
		next if ($c eq '#');
		return $len if ($c eq 'S');
		$len++;
		$pq->insert(sprintf("%d\t%d\t%d",$x+1,$y,$len), $len);
		$pq->insert(sprintf("%d\t%d\t%d",$x-1,$y,$len), $len);
		$pq->insert(sprintf("%d\t%d\t%d",$x,$y+1,$len), $len);
		$pq->insert(sprintf("%d\t%d\t%d",$x,$y-1,$len), $len);
	}
	die("S not found!");
}

sub bfs2
{
	my ($robots,@grid) = @_;
	my $pq = new List::PriorityQueue;
	$pq->insert("$robots\t0", 0);
	my %seen = ();
	while (my $key = $pq->pop()) {
#		printf("%s\n",$key);
		my ($robots,$len) = split(/\t/,$key);
		next if ($seen{$robots}); # Seen this config before?
		$seen{$robots}++;
		my @robots = split(/;/,$robots);
		my $found = 0;
		foreach (@robots) {
			my ($x,$y) = split(/,/);
			if (substr($grid[$y],$x,1) eq 'S') {
				$found++;
			}
		}
		if ($found >= scalar(@robots)) {
			return $len;
		}
		$len++;
		foreach ([1,0],[-1,0],[0,1],[0,-1]) {
			my ($dx,$dy) = @{$_};
			my @nextpos = ();
			foreach (@robots) {
				my ($x,$y) = split(/,/);
				my ($nx,$ny) = ($x+$dx,$y+$dy);
				my $c = substr($grid[$ny],$nx,1);
				if ($c eq '#') {
					($nx,$ny) = ($x,$y); # Could not move!
				}
				push(@nextpos, "$nx,$ny");
			}
			$pq->insert(sprintf("%s\t%d",join(";",@nextpos),$len), $len);
		}
	}
	die("S not found!");
}

sub bfs2track
{
	my ($robots,@grid) = @_;
	my $pq = new List::PriorityQueue;
	$pq->insert("$robots\t0\t", 0);
	my %seen = ();
	my @dirs = ('>','v','<','^');
	while (my $key = $pq->pop()) {
#		printf("%s\n",$key);
		my ($robots,$len,$path) = split(/\t/,$key);
		next if ($seen{$robots}); # Seen this config before?
		$seen{$robots}++;
		my @robots = split(/;/,$robots);
		my $found = 0;
		foreach (@robots) {
			my ($x,$y) = split(/,/);
			if (substr($grid[$y],$x,1) eq 'S') {
				$found++;
			}
		}
		if ($found >= scalar(@robots)) {
			printf("%s\n",$path);
			return $len;
		}
		$len++;
		my $dir = 0;
		foreach ([1,0],[-1,0],[0,1],[0,-1]) {
			my ($dx,$dy) = @{$_};
			my @nextpos = ();
			foreach (@robots) {
				my ($x,$y) = split(/,/);
				my ($nx,$ny) = ($x+$dx,$y+$dy);
				my $c = substr($grid[$ny],$nx,1);
				if ($c eq '#') {
					($nx,$ny) = ($x,$y); # Could not move!
				}
				push(@nextpos, "$nx,$ny");
			}
			$pq->insert(sprintf("%s\t%d\t%s",join(";",@nextpos),$len, $path.$dirs[$dir]), $len);
			$dir++;
		}
	}
	die("S not found!");
}
