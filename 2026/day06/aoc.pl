#!perl -w

# HP best time 28.7 ms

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
my %removed = ();
my @outside = ();
my %layer = ();

my %coords = ();
my %pos = ();
my %links = ();

my %used = ();

my @DX = (1,0,-1,0);
my @DY = (0,1,0,-1);

my $layer = 0;
while (1) {
	
	my %cnt = ();

	my $total = 0;
	foreach (@lines) {
		my ($a, $b) = split(/-/);
		next if ($removed{$a});
		#$cnt{$a}++;
		my @n = split(/,/,$b);
		foreach (@n) {
			if ($layer == 0) {
				push(@{$links{$a}}, $_);
				push(@{$links{$_}}, $a);
			}
			next if ($removed{$_});
			$cnt{$a}++;
			$cnt{$_}++;
			$total++;
		}
	}
	my $nodes = scalar(keys %cnt);

#	printf("Found $nodes nodes in layer $layer\n");
	last unless ($nodes);
	my $side = 41-$layer*2;
#	printf("Found $total links, expected %d\n", $side*($side-1)*2);
	my @links = sort {$cnt{$a} <=> $cnt{$b}} (keys %cnt);
	my @out = ();
	foreach (@links) {
		if ($cnt{$_} < 4) { 
			$removed{$_}++; 
			push(@out, $_);
			$layer{$_} = $layer;
		}
		else {
			$part1 = $_;
		}
	}
	@out = sort {$cnt{$a} <=> $cnt{$b}} @out;
#	printf("Outside: %s\n", join(" ",map {sprintf("%d,%d", $cnt{$_}, $_)} @out)); 
#	if (scalar(@out) == 1) {
#		$part1 = $out[0];
#		last;
#	}
#	@out = sort {scalar(@{$links{$a}}) <=> scalar(@{$links{$b}})} @out;
	push(@outside, join(",", @out));
	my ($tl,$next) = (0,0);
	my @DX = (1,0,-1,0);
	my @DY = (0,1,0,-1);
	
	if ($layer == 0) {
		my @o = sort {$a <=> $b} @out[0..3];
		$tl = $o[0];
		$used{$tl}++;
		my $cc = "0,0";
		$coords{$cc} = $tl;
		$pos{$tl} = $cc;
#		printf("$cc $tl\n");
		my @n = @{$links{$tl}};
		@n = sort {$a <=> $b} @n;
		$next = $n[0];
		$used{$next}++;
		$cc = "0,1";
		$coords{$cc} = $next;
		$pos{$next} = $cc;
#		printf("0,1 $next\n");
		#$coords{"1,0"} = ${$links{$tl}}[1];
		# Follow around to the right
		my $x = 2;
		my $y = 0;
		my $dir = 0;
		while (1) {
			$cc = sprintf("%d,%d",$y, $x);
			my $curr = $next;
			my $found = 0;
			undef($next);
			foreach (@{$links{$curr}}) {
				next if (defined($used{$_}));
				next if ($cnt{$_} > 3);
				# next unless (defined($removed{$_}));
				die("Multiple choices in layer 0: $_") if ($found);
				$next = $_;
				$found = 1;
			}
			if (!$found) {
#				printf("Links from $curr at $cc: %s\n", join(",",@{$links{$curr}}));
				last;
			}
#			printf("Located next ($next) at $cc with %d live links\n", $cnt{$next});
			$coords{$cc} = $next;
			$pos{$next} = $cc;
			$used{$next}++;
			last if ($next == $tl);
			if ($cnt{$next} == 2) { #Turn right
#				printf("Turning right at $cc\n");
				$dir = ($dir+1) & 3;
			}
			$x += $DX[$dir]; $y += $DY[$dir];
		}
#		printf("Found %d coords by layer $layer\n", scalar(keys %coords));
	}
	else {
		# Follow around to the right
		my $x = $layer;
		my $y = $layer;
		my $dir = 0;
		
		my $cc = "$y,$x";
		my $leftcc = sprintf("%d,%d", $y,$x-1);
		my $left = $coords{$leftcc};
		my $acc = sprintf("%d,%d", $y-1,$x);
		my $abov = $coords{$acc};
		my $tl = undef;
		foreach (@{$links{$left}}) {
			next if (defined($used{$_}));
			my $l = $_;
			foreach (@{$links{$abov}}) {
				next if (defined($used{$_}));
				if ($l == $_) {
					die("Multiple alternatives in layer $layer (".join(",",@{$links{$left}}).") (".join(",",@{$links{$abov}}).")") if (defined($tl));
					$tl = $_;
				}
			}
			
		}
		die("Could not locate TL node in layer $layer") unless (defined($tl));
		$coords{$cc} = $tl;
		$pos{$tl} = $cc;
		$used{$tl}++;
#		printf("$cc $tl in layer $layer\n");
		
		
		# Find next node to the right:
		# We just located the TL node
		$x++;
		$cc = "$y,$x";
		$acc = sprintf("%d,%d", $y-1,$x);
		$abov = $coords{$acc};
		my $next = undef;
		foreach (@{$links{$tl}}) {
			next if (defined($used{$_}));
			my $l = $_;
			foreach (@{$links{$abov}}) {
				next if (defined($used{$_}));
				if ($l == $_) {
					die("Multiple alternatives in layer $layer") if (defined($next));
					$next = $_;
				}
			}
		}
		die("Could not locate second node in layer $layer") unless (defined($next));

		$coords{$cc} = $next;
		$pos{$next} = $cc;
		$used{$next}++;
#		printf("$cc $next in layer $layer\n");

		$x++;
		while (1) {
			$cc = sprintf("%d,%d",$y, $x);
			my $curr = $next;
			my $found = 0;
			$next = undef;
			foreach (@{$links{$curr}}) {
				next if (defined($used{$_}));
				next if ($cnt{$_} > 3);
				die("Multiple alternatives scanning layer $layer") if (defined($next));
				# next unless (defined($removed{$_}));
				$next = $_;
				$found = 1;
			}
			if (!$found) {
				last;
				#die("Links from $curr at $cc: %s\n", join(",",@{$links{$curr}}));
			}
#			printf("Used 467 121\n") if ($next == 467);
#			printf("Located next ($next) at $cc with %d live links\n", $cnt{$next});
			$coords{$cc} = $next;
			$pos{$next} = $cc;
			$used{$next}++;
			last if ($next == $tl);
			if ($cnt{$next} == 2) { #Turn right
#				printf("Turning right at $cc\n");
				$dir = ($dir+1) & 3;
			}
			$x += $DX[$dir]; $y += $DY[$dir];
		}
#		printf("Found %d coords by layer $layer\n", scalar(keys %coords));
	}
	$layer++;
}

# Target:
my %node = ();
$node{1} = "47,30";
$node{2} = "29,59";
$node{3} = "56,35";

#printf("Node 1 at %s, 2 at %s, 3 at %s 2026 at %s\n", $pos{1}, $pos{2}, $pos{3}, $pos{2026});
# Flip x axis and transpose so that node 3 is correct
sub newpos
{
	my ($cc) = @_;
	my ($y,$x) = split(/,/, $cc);
	# Flip x and align:
	my $nx = 60-$x;
	my $ny = 26+$y;
	return "$nx,$ny";
}

#printf("Node 1 at %s, 2 at %s, 3 at %s 2026 at %s\n", newpos($pos{1}), newpos($pos{2}), newpos($pos{3}), newpos($pos{2026}));
$part2 = newpos($pos{2026});

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
