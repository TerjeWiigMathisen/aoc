#!perl -w
use strict;
use Time::HiRes qw (time);
use English;

my $part1 = 0;
my $part2 = 0;

my $start = time;

my @lines = ();

sub shortest
{
	my ($s) = @_;
	for (my $l = 1; $l < length($s); $l++) {
		my $fix = 0;
		my $pat = '?' x $l;
#		printf("$pat $s\n");
		for (my $i = 0; $i < length($s); $i += $l) {
			my $sub = substr($s,$i,$l);
			for (my $k = 0; $k < length($sub); $k++) {
				if (substr($pat,$k,1) ne substr($sub,$k,1) && substr($pat,$k,1) ne '?' && substr($sub,$k,1) ne '?') {
#					if (substr($pat,$k,1) ne '?' && substr($sub,$k,1) ne '?') {
						# Cannot work!
						goto nextlen;
					
				}
				if (substr($sub,$k,1) ne '?') {
					substr($pat,$k,1) = substr($sub,$k,1);
#					printf("%s -> %s (%s)\n", $pat, substr($pat x length($s),0,length($s)), $s);
					$fix++;
				}
			}
		}
		return $l;
nextlen:
	}
	return length($s);
}

while (<>) {
	chomp;
	push(@lines, $_);
	my $p = shortest($_);
#	printf("%-10s %3d\n", $_, $p);
	$part1 += $p;
}

$part2 = shortest(join('',@lines));

#part1

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
