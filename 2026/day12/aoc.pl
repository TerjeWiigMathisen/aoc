#!perl -w
use strict;
use Time::HiRes qw (time);
use English;
use Array::Heap::ModifiablePriorityQueue;

my $part1 = 0;
my $part2 = 0;

my $start = time;

my @lines = ();

while (<>) {
	chomp;
	push(@lines, $_);
}
my $inp = join("\n",@lines);

my %maps = ();

my @rooms = split("\n\n\n",$inp);

foreach (@rooms) {
	my ($name, $recursive, $mundane) = split(/\n\n/);
	$name = substr($name,6,1);
	my @rec = split(/\n/,$recursive);
	my @mun = split(/\n/, $mundane);
	$maps{$name}->{rec} = \@rec;
	$maps{$name}->{mun} = \@mun;
	# $maps{$name}->@len = munlen(@mun);
	my @lt = munlen(scalar(@mun)>>1,@mun);
	#printf("Room '%s' lt: %s\n",$name, join(",", (map {defined($_)? $_ : 'undef'} @lt))); 
	my @dn = munlen(0,@mun);
	#printf("Room '%s' dn: %s\n",$name, join(",", (map {defined($_)? $_ : 'undef'} @dn))); 
	my @up = munlen(scalar(@mun)-1,@mun);
	#printf("Room '%s' up: %s\n",$name, join(",", (map {defined($_)? $_ : 'undef'} @up)));
	my @lens = ($up[0],$lt[0],$dn[0],$up[2],$dn[1],$lt[3]);
	printf("Room '%s' length: %s\n", $name, join(",", map {defined($_)? $_ : 'undef'} @lens));
}

sub munlen
{
	my ($sy, @mun) = @_;
	my $sx = index($mun[$sy],".");
	my $pq = new Array::Heap::ModifiablePriorityQueue;
	$pq->add("$sx,$sy,0",0);
	my %seen = ();
	my @exits = (undef,undef,undef,undef);
	my $exits = 0;
	my $W = length($mun[0]);
	my $H = scalar(@mun);
	while (my $key = $pq->get()) {
		last if ($exits >= 4);
		
		my ($x,$y,$len) = split(/,/, $key);
		my $k = "$x,$y";
#		printf("%s\n",$k);
		next if $seen{$k};
		$seen{$k}++;
		
#		next if ($y < 0 || $y >= scalar(@mun));
#		next if ($x < 0 || $x >= length($mun[0]));
		next if (substr($mun[$y],$x,1) ne '.');
		next if ($y < 0);
		
		if ($x == length($mun[0])-1) {
			$exits[0] = $len;
			$exits++;
		}
		if ($y == scalar(@mun)-1) {
			$exits[1] = $len;
			$exits++;
		}
		if ($x == 0) {
			$exits[2] = $len;
			$exits++;
		}
		if ($y == 0) {
			$exits[3] = $len;
			$exits++;
		}

		$len++;
		foreach ([1,0],[-1,0],[0,1],[0,-1]) {
			my ($dx,$dy) = @{$_};
			my ($nx,$ny) = ($x+$dx,$y+$dy);
			if ($nx >= 0 && $ny >= 0 && $nx < $W && $ny < $H) {
				$pq->add("$nx,$ny,$len",$len);
			}
		}
	}
	return @exits;
}	

#part1

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
