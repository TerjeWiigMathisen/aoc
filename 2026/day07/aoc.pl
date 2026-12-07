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

my $test = q(
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
);
#part1

my %known = ();

sub node
{
	my ($node) = @_;
	if (defined($known{$node})) {return join(",", @{$known{$node}});}
	return $node;
}

sub addr
{
	my ($n) = @_;
	my @co = split(/,/, $n);
	if (scalar(@co) == 2) { return $n; }
	return node($n);
}

# Alias search: Two lines where all tokens match except one
my %alias = ();

sub alias
{
	my ($n) = @_;
	if (defined($alias{$n})) { return $alias{$n}; }
	return $n;
}

my %xdepend = ();

while (1) {
	printf(STDERR "%d lines\n",scalar(@lines));
	my @unknown = ();
	my $improve = 0;
	foreach (@lines) {
		my $found = 0;
		$xdepend{"X"}++;
		if (/^(\S+)\s+is at (\d+),(\d+)$/) {
			@{$known{alias($1)}} = ($2,$3);
			$found++;
			$improve++;
#			printf("ABS: $_\n");
		}
		elsif (/^(\S+) is ([+\-]\d+),([+\-]\d+) from (\S+)$/) {
			my ($node, $dx, $dy, $from) = (alias($1),$2,$3,alias($4));
			if (defined($known{$from})) {
				@{$known{$node}} = ($known{$from}[0]+$dx,$known{$from}[1]+$dy);
				$found++;
				$improve++;
#				printf("FRM: $_\n");
			}
			elsif (defined($known{$node})) {
				@{$known{$node}} = ($known{$node}[0]-$dx,$known{$node}[1]-$dy);
				$found++;
				$improve++;
#				printf("TO:  $_\n");
			}
			elsif ($xdepend{$node}) { $xdepend{$from}++; }
			elsif ($xdepend{$from}) { $xdepend{$node}++ }
		}
		elsif (/^(\S+) is between (\S+) and (\S+)$/) {
			my ($node, $a, $b) = (alias($1),sort(alias($2),alias($3)));
			if (defined($known{$a}) && defined($known{$b})) {
				@{$known{$node}} = (($known{$a}[0]+$known{$b}[0])/2,($known{$a}[1]+$known{$b}[1])/2);
				$found++;
				$improve++;
#				printf("BTW: $_\n");
			}
			elsif (defined($known{$node}) && defined($known{$b})) {
				my $dx = $known{$node}[0]-$known{$b}[0];
				my $dy = $known{$node}[1]-$known{$b}[1];
				@{$known{$a}} = ($known{$node}[0]+$dx,$known{$node}[1]+$dy);
				$found++;
				$improve++;
#				printf("N-B: $_\n");
			}
			elsif (defined($known{$node}) && defined($known{$a})) {
				my $dx = $known{$node}[0]-$known{$a}[0];
				my $dy = $known{$node}[1]-$known{$a}[1];
				@{$known{$b}} = ($known{$node}[0]+$dx,$known{$node}[1]+$dy);
				$found++;
				$improve++;
#				printf("N-A: $_\n");
			}
			elsif ($xdepend{$node} || $xdepend{$a} || $xdepend{$b}) {
				$xdepend{$node}++;
				$xdepend{$a}++;
				$xdepend{$b}++;
			}
		}
		else {die("Could not parse $_"); }
		if (not $found) {
			push(@unknown, $_);
		}
	}
	@lines = @unknown;
	last if (defined($known{"X"}));
	if (not $improve) {
		for (my $iter = 0; $iter < 5; $iter++) {
			for (my $i = 0; $i < scalar(@lines)-1; $i++) {
				my @i = sort map {alias($_)} split(" ", $lines[$i]);
				for (my $j = $i+1; $j < scalar(@lines); $j++) {
					my @j = sort map {alias($_)} split(" ", $lines[$j]);
					next unless (scalar(@i) == scalar(@j));
					my $diff = 0;
					my @diff = ();
					for (my $k = 0; $k < scalar(@i); $k++) {
						if (alias($i[$k]) ne alias($j[$k])) { 
							$diff++;
							push(@diff,$i[$k],$j[$k]);
						}
					}
					if ($diff == 1) {
	#					printf("Matching lines:\n%s\n%s\n", $lines[$i], $lines[$j]);
						@diff = sort @diff;
						$alias{$diff[0]} = $diff[1];
						if (defined($known{$diff[1]})) { $known{$diff[0]} = $known{$diff[1]}; }
#						else { $known{$diff[1]} = $known{$diff[0]}; }
						$improve++;
					}
				}
			}
		}
		foreach(sort keys %known) {
			printf("%s is at %s\n", alias($_), addr(alias($_)));
		}
		foreach(sort @unknown) {
			my @words = map {addr(alias($_))} split(" ", $_);
			printf("%s\n",join(" ",@words));
		}

		printf(STDERR "Found %d aliases\n", $improve);
		last; # unless($improve);
	}
}

my %xu = ();
foreach (keys %xdepend) {
	$_ = alias($_);
	if (not $known{$_}) { $xu{$_}++; }
} 
printf("%s\n%d keys", join(" ", sort keys %xu), scalar(keys %xu));

$part1 = join(",",@{$known{"SHOVEL"}});
$part2 = join(",",@{$known{"X"}});

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
