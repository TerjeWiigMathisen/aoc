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

my %cache = ();

my %names = ();
my $W;
my $H;

my @rooms = split("\n\n\n",$inp);

foreach (@rooms) {
	my ($name, $recursive, $mundane) = split(/\n\n/);
	$name = substr($name,6,1);
	$names{$name}++;
	my @rec = split(/\n/,$recursive);
	my @mun = split(/\n/, $mundane);
	$maps{$name}->{rec} = \@rec;
	$maps{$name}->{mun} = \@mun;
	$H = scalar(@mun);
	$W = length(@mun[0]);
	
	my @lt = munlen($W-1,$H>>1,@mun);
#	printf("Room '%s' lt: %s\n",$name, join(",", (map {defined($_)? $_ : 'undef'} @lt)));
	$cache{"$name,0,0,0"} = $lt[1];
	$cache{"$name,0,0,1"} = $lt[2];
	$cache{"$name,0,0,2"} = $lt[3];
	my @up = munlen($W>>1,$W-1,@mun);
#	printf("Room '%s' up: %s\n",$name, join(",", (map {defined($_)? $_ : 'undef'} @up))); 
	$cache{"$name,0,1,2"} = $up[2];
	$cache{"$name,0,1,3"} = $up[3];
	my @dn = munlen($W>>1,0,@mun);
#	printf("Room '%s' rt: %s\n",$name, join(",", (map {defined($_)? $_ : 'undef'} @lt))); 
	$cache{"$name,0,2,3"} = $dn[3];
}

foreach (sort (keys %cache)) {
	printf("%s: %s\n", $_, defined($cache{$_})?$cache{$_}:'undef');
}

sub fill_cache
{
	my ($lvl) = @_;
	foreach (keys %names) {
		my $name = $_;
		my @rec = @{$maps{$name}->{rec}};
		my @lt = reclen($lvl,$W-1,$H>>1,@rec);
		printf("Room '%s' $lvl lt: %s\n",$name, join(",", (map {defined($_)? $_ : 'undef'} @lt)));
		$cache{"$name,$lvl,0,0"} = $lt[1];
		$cache{"$name,$lvl,0,1"} = $lt[2];
		$cache{"$name,$lvl,0,2"} = $lt[3];
	}
}

sub munlen
{
	my ($sx,$sy, @mun) = @_;
	my $pq = new Array::Heap::ModifiablePriorityQueue;
	$pq->add("$sx,$sy,1",0);
	my %seen = ();
	my @exits = (undef,undef,undef,undef);
	my $exits = 0;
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
		
		if ($x == $W-1) {
			$exits[0] = $len;
			$exits++;
		}
		if ($y == $H-1) {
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
