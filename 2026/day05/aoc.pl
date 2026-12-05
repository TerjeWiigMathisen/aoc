#!perl -w
use strict;
use Time::HiRes qw (time);
use English;

my $part1 = 0;
my $part2 = 0;

my $start = time;

my @lines = ();

# [oct] [1->9] [*9] [*5] [/3] [6] [bksp] [9] [0->2]

sub press
{
	my ($disp, $b) = @_;
	if ($b eq '[oct]') { return sprintf("%o",$disp); }
	if ($b =~ /\[(\d)\-\>(\d)\]/) { 
		my ($f, $t) = ($1, $2);
		$disp =~ s/\Q$f\E/$t/g;
		return $disp;
	}
	if ($b =~ /\[\*(\d)\]/) { return $disp * $1; }
	if ($b =~ /\[\/(\d)\]/) { return int($disp / $1); }
	if ($b =~ /\[(\d)\]/) { return ($disp.$1)*1; } # mul by 1 in case we started with a zero!
	if ($b eq '[bksp]') { return int($disp/10); }
	else { die("unknown button $b"); }
	return $disp;
}
	
sub reach
{
	my (@b) = @_;
	my %reach = ();
	$reach{0}++;
	for (my $i = 0; $i < scalar(@b); $i++) {
		my $b = $b[$i];
		my $disp = press('0', $b);
		$reach{$disp}++;
		if ($reach{$disp} == 1) {
#			printf("$disp %s\n", join(",",$b));
		}
			for (my $j = 0; $j < scalar(@b); $j++) {
				my $b1 = $b[$j];
				my $disp2 = press($disp, $b1);
				$reach{$disp2}++;
				# if ($disp2 == 22) { printf("$b, $b1 -> 22\n"); }
				if ($reach{$disp2} == 1) {
#					printf("$disp2 %s\n", join(",",$b, $b1));
				}
					if ($disp2  == 81) {
#						printf("Found 81\n");
					}
					for (my $k = 0; $k < scalar(@b); $k++) {
						my $b2 = $b[$k];
						my $disp3 = press($disp2, $b2);
						# if ($disp3 == 22) { printf("$b, $b1, $b2 -> 22\n"); }
						$reach{$disp3}++;
						if ($reach{$disp3} == 1) {
#							printf("$disp3 %s\n", join(",",$b, $b1, $b2));
						}
					}
#				}
#			}
		}
	}
	return (sort {$a <=> $b} (keys %reach));
}

while (<>) {
	chomp;
	push(@lines, $_);
}

my @b = split(/ /,$lines[0]);
#printf("%s\n", join(",",@b));

#part1

my @reach = reach(@b);
#printf("%s\n", join(",",@reach));
$part1 = 0;
foreach (@reach) {
	$part1 += $_;
}

@reach = (0) x 10000;
my @new = (0);

sub reach3
{
	my $i = 0;
	while ($i < scalar(@new)) {
		my $disp = $new[$i]; $i++;
		for (my $i = 0; $i < scalar(@b); $i++) {
			my $b = $b[$i];
			my $d = press($disp, $b);
			next if (length($d) > 4);
			$reach[$d]++;
			if ($reach[$d] == 1) {
				push(@new, $d);
			}
		}
	}
}

my %reach = ();

sub reach2
{
	no warnings 'recursion';
	my ($disp) = @_;
	for (my $i = 0; $i < scalar(@b); $i++) {
		my $b = $b[$i];
		my $d = press($disp, $b);
		next if (length($d) > 4);
		$reach{$d}++;
		if ($reach{$d} == 1) {
#			printf("$d %s\n", join(",",$b));
			reach2($d, @b);
		}
	}
}

reach3();

#@reach = (sort {$a <=> $b} (keys %reach));
#printf("%s\n", join(",",@reach));
$part2 = 0;
foreach (sort {$a <=> $b} @new) {
	$part2 += $_;
	# printf("%d\n",$_);
}

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
