#!perl -w
use strict;
use Time::HiRes qw (time);
use English;

my $start = time;

my @lines = ();

while (<>) {
	chomp;
	push(@lines, $_);
}

#part1

my $seed = (split(" ",$lines[0]))[-1];
my $str = (split(" ",$lines[1]))[-1];
my $len = (split(" ",$lines[2]))[-1];

sub step
{
	my ($seed, $snr) = @_;
	my $s = substr($seed,$snr-1, $snr);
	$s = reverse $s;
	return $seed.$s;
}

sub nth
{
	my ($seed, $m) = @_;
	my $len = length($seed);
	if ($m <= $len) {return substr($seed,$m-1,1); }
	my $step = 0;
	while ($len < $m) {
		$step++;
		$len += $step;
#		printf("$step:$len ");
	}
	my $extra = $len-$m;
	# Last copy was step bytes from step, reversed, so pick the extra byte
	return nth($seed, $step+$extra);
}

sub nthloop
{
	my ($seed, $m, $stp) = @_;
	while () {
		my $len = length($seed);
		if ($m < $len) {return (substr($seed,$m-1, 1), $m-1); }
		my $step = $stp;
		while ($len < $m) {
			$step++;
			$len += $step;
	#		printf("$step:$len ");
		}
	    $m = $step+$len-$m;
	}# Last copy was step bytes from step, reversed, so pick the extra byte
}

sub part1
{
	my ($seed, $start, $len) = @_;
	my $step = 0;
	while (length($seed) <= $start+$len) {
		$step += 1;
		$seed = step($seed, $step);
	}
	return (substr($seed,$start-1,$len), $step, $seed);
}

my ($part1, $stp, $seed1) = part1($seed, $str, $len);

$OUTPUT_AUTOFLUSH = 1;

#printf("part1:$part1\npart1 nthloop:");
#$part1 = "";
#for (my $i = $str; $i < $str+$len; $i++) {
#	my ($p, $o) = nthloop($seed1, $i, $stp);
#	printf("$p $o\n");
#	$part1 .= $p;
#}

#printf("\npart2 nthloop:");
#my $part2 = "";

$str += 100000000000000;

#for (my $i = $str; $i < $str+$len; $i++) {
#	my $p = nthloop($seed, $i, 0);
#	printf("$p");
#	$part2 .= $p;
#}
#printf("\n");

my $part2 = "";
my ($f,$f0) = nthloop($seed1, $str, $stp);
my ($l, $l0) = nthloop($seed1, $str + $len-1, $stp);
if (abs($l0-$f0)+1 == $len) {
	if ($f0 < $l0) {
		$part2 = substr($seed1,$f0,$len);
	}
	else {
		$part2 = reverse substr($seed1, $l0, $len);
	}
#	printf(STDERR "Fast find\n");
}
else {
	for (my $i = $str; $i < $str+$len; $i++) {
		my ($p, $o) = nthloop($seed1, $i, $stp);
#		printf("$p $o\n");
		$part2 .= $p;
	}
#	printf("\n");
}

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
