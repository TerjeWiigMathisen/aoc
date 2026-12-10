#!perl -w
use strict;
use Time::HiRes qw (time);
use English;

$OUTPUT_AUTOFLUSH = 1;

my $part1 = 0;
#my $part2 = 0;

my $start = time;

my @lines = ();

while (<>) {
	chomp;
	push(@lines, $_);
}
my $W = length($lines[0]);
my $H = scalar(@lines);
my @grid = ();
push(@grid, '#' x ($W+2));
foreach (@lines) {
	push(@grid, '#'.$_.'#');
}
push(@grid, '#' x ($W+2));

#part1

#              0123456789012345
my $PATTERN = 'xxxFx-7xxL|xJxxx';

#printf("%s\n\n", join("\n", @grid));

sub fill_in_fixed
{
  my (@grid) = @_;
#  printf("Before fix:\n%s\n\n",join("\n",@grid));
  while (1) {
	my $fixed = 0;
	for (my $y = 1; $y <= $H; $y++) {
		for (my $x = 1; $x <= $W; $x++) {
			my $curr = substr($grid[$y],$x,1);
			next if ($curr ne '.');
			my $lt = substr($grid[$y],$x-1,1);
			my $rt = substr($grid[$y],$x+1,1);
			my $up = substr($grid[$y-1],$x,1);
			my $dn = substr($grid[$y+1],$x,1);
			my $bits = 0;
			my $dirs = 0;
			my $force = 0;
			my $forcebits = 0;
			if ($lt eq 'L' && $rt eq 'J') {
#				printf("");
			}
			if (index('FL-.', $lt) >= 0) {
				$dirs |= 4;
				$bits++;
				if ($lt ne '.') {
					$force |= 4;
					$forcebits++;
				}
			}
			if (index('J7-.', $rt) >= 0) {
				$dirs |= 1;
				$bits++;
				if ($rt ne '.') {
					$force |= 1;
					$forcebits++;
				}
			}
			if (index('F7|.', $up) >= 0) {
				$dirs |= 8;
				$bits++;
				if ($up ne '.') {
					$force |= 8;
					$forcebits++;
				}
			}
			if (index('LJ|.', $dn) >= 0) {
				$dirs |= 2;
				$bits++;
				if ($dn ne '.') {
					$force |= 2;
					$forcebits++;
				}
			}
			#die("Impossible config $curr at $x,$y") if ($bits < 2);
			if ($forcebits == 2) {
				substr($grid[$y],$x,1) = substr($PATTERN,$force,1);
				$fixed++;
				next;
			}

			next if ($bits != 2);
			
			substr($grid[$y],$x,1) = substr($PATTERN,$dirs,1);
			$fixed++;
		}
	}
	last unless ($fixed);
  }
#	printf("%s\n\n", join("\n", @grid));
#  printf("After fix:\n%s\n\n",join("\n",@grid));
  return @grid;
}

@grid = fill_in_fixed(@grid);

printf("part1 grid result:\n%s\n\n", join("\n", @grid));

my $TYPES = "#.|-F7LJ";
my @TIMES = (0,0,2,3,5,7,11,13);

sub printcost
{
	my (@grid) = @_;
	my $tot = 0;
	for (my $y = 1; $y <= $H; $y++) {
		for (my $x = 1; $x <= $W; $x++) {
			my $curr = substr($grid[$y],$x,1);
			my $basetype = index($TYPES,$curr);
			die("Bad char $curr") if ($basetype < 0);
			my $basetime = $TIMES[$basetype];
			my $postime = $basetime * ($y + ($x-1)*1000);
			$tot += $postime;
		}
	}
	return $tot;
}

$part1 = printcost(@grid);
printf("part1: $part1\n");

# part2
my @DX = (1,0,-1,0);
my @DY = (0,1,0,-1);

my $stripped = join("",@lines);
$stripped =~ s/#//g;
my $TOTLEN = length($stripped);
printf("Total path len=%d\n", $TOTLEN);

my $maxlen = 0;

sub traverse 
{
	my ($sx,$sy,$dir, $len, @grid) = @_;
	my ($x, $y) = ($sx,$sy);
	my %seen = ();
	$seen{"$x,$y"}++;
	
	while (1) {
		$x += $DX[$dir];
		$y += $DY[$dir];
		if ($seen{"$x,$y"}) {
			return ($len, $x, $y, $dir) if ($len == $TOTLEN);
			return -1; # Dead end
		}
		$seen{"$x,$y"}++;
		my $curr = substr($grid[$y],$x,1);
		my $type = index($TYPES, $curr);
		return ($len, $x-$DX[$dir], $y-$DY[$dir], $dir) if ($curr eq '.'); # '.'

		$len++;
		return -1000 if ($type == 0); # Cannot hit any '#'

		# if (($x == $sx && $y == $sy) || $len >= $TOTLEN) {
			# my $part2 = printcost(@grid);
			# printf("part2: %d\n",$part2);
			# return ($len, $x, $y, $dir);
		# }

		# if ($len > $maxlen) {
			# printf("$curr at ($x,$y,$dir):$len\n");
			# $maxlen = $len;
			# if ($len >= $TOTLEN) {
				# my $p2 = printcost(@grid);
				# printf("Current cost: %d\n",$p2);
				# die();
			# }
		# }

		if ($dir == 0) {
			if ($curr eq '7') {$dir = 1;}
			elsif ($curr eq 'J') {$dir = 3; }
			elsif ($curr eq '-') {}
			else {
				return -$len;
			}
		}
		elsif ($dir == 1) {
			if ($curr eq 'L') {$dir = 0;}
			elsif ($curr eq 'J') {$dir = 2; }
			elsif ($curr eq '|') {}
			else {
				return -$len;
			}
		}
		elsif ($dir == 2) {
			if ($curr eq 'L') {$dir = 3;}
			elsif ($curr eq 'F') {$dir = 1; }
			elsif ($curr eq '-') {}
			else {
				return -$len;
			}
		}
		elsif ($dir == 3) {
			if ($curr eq 'F') {$dir = 0;}
			elsif ($curr eq '7') {$dir = 2; }
			elsif ($curr eq '|') {}
			else {
				return -$len;
			}
		}
	}
	return ($len,$x,$y,$dir);
#	printf("%s\n\n", join("\n", @grid));
}

my @SCHARS = (['J','7','-'],['L','J','|'],['L','F','-'],['F','7','|']);
my @SDIRS  = ([3,1,0],[0,2,1],[3,1,2],[0,2,3]);

my $DOTS = 0;

sub part2flat
{
	no warnings 'recursion';
	my ($lvl, $sx,$sy, $sdir, $slen) = @_;
	$lvl++;
	printf("$lvl:\r");

#	@grid = fill_in_fixed(@grid); # Try to place any fixed nodes
	my ($len, $x, $y,$dir) = traverse($sx,$sy,$sdir, $slen, @grid);
#	my ($len, $x, $y,$dir) = traverse(1,1,0, 0, @grid);
	return ($len,0) if ($len < 0); # Dead end
	if ($DOTS == 0) {
		my $p2 = printcost(@grid);
		return ($TOTLEN, $p2);
	}

	my $curr = substr($grid[$y],$x,1);
	if ($len > $maxlen) {
#		printf("New max $len at $curr ($x,$y):$len\n%s\n\n", join("\n", @grid));
		printf("$len\r");
		$maxlen = $len;
	}
	$x += $DX[$dir];
	$y += $DY[$dir]; # Will always hit '.'
	
	$curr = substr($grid[$y],$x,1);
	die("Did not hit '.' at $x,$y") unless ($curr eq '.');
	
	my $type = index($TYPES, $curr);
	return (-1,0) if ($type == 0); # Cannot hit any '#'

	my @chars = @{$SCHARS[$dir]};
	my @dirs = @{$SDIRS[$dir]};
#	printf("%s, %s\n", join("",@chars), join("-",@dirs));

	my $maxl = 0;
	$DOTS--;
	for (my $i = 0; $i < 3; $i++) {
		substr($grid[$y],$x,1) = $chars[$i];
		my ($l,$r) = part2flat($lvl,$x,$y,$dirs[$i],$len);
		if ($l > $maxl) { 
			printf("$lvl: $l\r");
			$maxl = $l;
		}
		return ($l,$r) if ($l >= $TOTLEN);
	}
	substr($grid[$y],$x,1) = '.';
	$DOTS++;
	return ($maxl,0);
}

my $g = join("",@grid);
$g =~ s/[^\.]//g;
printf("%d dots to fill\n",length($g));
$DOTS = length($g);

#my ($len, $part2) = part2(0,1,1,0,0,@grid);
my ($len, $part2) = part2flat(0,1,1,0,1);
printf("Found $len\n%s\n\n", join("\n", @grid));

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
