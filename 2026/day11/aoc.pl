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

sub part1
{
	my ($acc) = @_;
	foreach (@lines) {
		if (/acc = acc + (\d+) if acc \< (\d+)/) {
			$acc += $1 if ($acc < $2);
		}
		elsif (/acc = (\d+) - acc if acc \< (\d+)/) {
			$acc = $1 - $acc if ($acc < $2);
		}
		elsif (/acc = acc + (\d+) if acc \> (\d+)/) {
			$acc += $1 if ($acc > $2);
		}
		elsif (/acc = (\d+) - acc if acc \> (\d+)/) {
			$acc = $1 - $acc if ($acc > $2);
		}
		elsif (/acc = acc + (\d+)/) {
			$acc += $1;
		}
		elsif (/acc = (\d+) - acc/) {
			$acc = $1 - $acc;
		}
		else { die("Unknown instruction $_"); }
	}
	return $acc;
}

sub part1w
{
	my ($acc, @lines) = @_;
	foreach (@lines) {
		my @w = split();
		if (scalar(@w) == 9) {
			if ($w[2] eq 'acc' && $w[7] eq '<') {
				# if (/acc = acc + (\d+) if acc \< (\d+)/) {
				$acc += $w[4] if ($acc < $w[8]);
			}
			elsif ($w[4] eq 'acc' && $w[7] eq '<') {
			# elsif (/acc = (\d+) - acc if acc \< (\d+)/) {
				$acc = $w[2] - $acc if ($acc < $w[8]);
			}
			# elsif (/acc = acc + (\d+) if acc \> (\d+)/) {
			elsif ($w[2] eq 'acc' && $w[7] eq '>') {
				$acc += $w[4] if ($acc > $w[8]);
			}
			elsif ($w[4] eq 'acc' && $w[7] eq '>') {
			# elsif (/acc = (\d+) - acc if acc \< (\d+)/) {
				$acc = $w[2] - $acc if ($acc > $w[8]);
			}
			else { die("Unknown instruction $_"); }
		}
		elsif ($w[2] eq 'acc') {
			$acc += $w[4];
		}
		elsif ($w[4] eq 'acc') {
			$acc = $w[2] - $acc;
		}
		else { die("Unknown instruction $_"); }
	}
	return $acc;
}

sub part2w
{
	my ($acc) = @_;
	my @ranges = ([$acc,$acc+1]);
	for (my $i = scalar(@lines)-1; $i >= 0; $i--) {
		$_ = $lines[$i];
		my @w = split();
		my $line = $_;
		my @r = ();
		if (scalar(@w) == 9) {
			my $lim = $w[8];
			if ($w[2] eq 'acc' && $w[7] eq '<') { # acc+ if <
				foreach (@ranges) {
					my ($f,$t) = @{$_};
					my ($pf,$pt) = ($f-$w[4],$t-$w[4]);
					if ($pt <= $lim) {
						push(@r,[$pf,$pt]);
					}
					elsif ($pf < $lim) { # Split!
						push(@r,[$pf,$lim]);
					}
					if ($f >= $lim) {
						push(@r,[$f,$t]);
					}
					elsif ($t >= $lim) {
						push(@r,[$lim,$t]);
					}
				}
			}
			elsif ($w[4] eq 'acc' && $w[7] eq '<') { # n - acc if <
				foreach (@ranges) {
					my ($f,$t) = @{$_};
					my ($pf,$pt) = ($w[2]-$t+1,$w[2]-$f+1);
					if ($pt <= $lim) {
						push(@r,[$pf,$pt]);
					}
					elsif ($pf < $lim) { # Split!
						push(@r,[$pf,$lim]);
					}
					if ($f >= $lim) {
						push(@r,[$f,$t]);
					}
					elsif ($t >= $lim) {
						push(@r,[$lim,$t]);
					}
				}
			}
			elsif ($w[2] eq 'acc' && $w[7] eq '>') { # +
				foreach (@ranges) {
					my ($f,$t) = @{$_};
					my ($pf,$pt) = ($f-$w[4],$t-$w[4]);
					if ($pf > $lim) {
						push(@r,[$pf,$pt]);
					}
					elsif ($pt > $lim+1) { # Split!
						push(@r,[$lim+1,$pt]);
					}
					if ($t <= $lim) {
						push(@r,[$f,$t]);
					}
					elsif ($f <= $lim) {
						push(@r,[$f,$lim+1]);
					}
				}
			}
			elsif ($w[4] eq 'acc' && $w[7] eq '>') { # n - acc
				foreach (@ranges) {
					my ($f,$t) = @{$_};
					my ($pf,$pt) = ($w[2]-$t+1,$w[2]-$f+1);
					if ($pf > $lim) {
						push(@r,[$pf,$pt]);
					}
					elsif ($pt > $lim+1) { # Split!
						push(@r,[$lim+1, $pt]);
					}
					if ($t <= $lim) {
						push(@r,[$f,$t]);
					}
					elsif ($f < $lim) {
						push(@r,[$f,$lim+1]);
					}
				}
			}
			else { die("Unknown instruction $_"); }
		}
		elsif ($w[2] eq 'acc') { # acc + num
			foreach (@ranges) {
				my ($f,$t) = @{$_};
				push(@r,[$f-$w[4],$t-$w[4]]);
			}
		}
		elsif ($w[4] eq 'acc') { # num - acc
			foreach (@ranges) {
				my ($f,$t) = @{$_};
				push(@r,[$w[2]-$t+1,$w[2]-$f+1]);
			}
		}
		else { die("Unknown instruction $_"); }
		
#		printf("%d ranges after $line\n",scalar(@r));

#		printf("$line\nus: %s\n",printranges(@r));
		@r = sort {${$a}[0] <=> ${$b}[0]} @r;
		my ($pf,$pt) = @{shift @r};
		@ranges = ();
		foreach (@r) {
			my ($f,$t) = @{$_};
			if ($f <= $pt) {
				if ($t > $pt) {$pt = $t; }
			}
			else {
				push(@ranges,[$pf,$pt]);
				($pf,$pt) = ($f,$t);
			}
#			printf("%s\n", printranges(@ranges));
		}
		push(@ranges,[$pf,$pt]);
		printf("$i: %d ranges\n", scalar(@ranges));
		
#		printf("$line\nmr: %s\n", printranges(@ranges));

		# foreach (@ranges) {
			# my ($f,$t) = @{$_};
			# my $step = $t-$f-1;
			# $step = 1 unless($step);
			# while ($f < $t) {
				# my $chk = part1w($f, @lines[$i..scalar(@lines)-1]);
				# if ($chk != 2026) {
					# printf("Got $chk from $f\n");
					# die;
				# }
				# $f+=$step;
			# }
		# }
	}
	my $cnt = 0;
	foreach (@ranges) {
		my ($f,$t) = @{$_};
		$cnt += $t-$f;
	}
	return $cnt;
}

sub printranges
{
	my (@ranges) = @_;
	my @r = ();
	foreach (@ranges) {
		my ($f,$t) = @{$_};
		die("Inverted range! $f,$t") if ($t < $f);
		push(@r, sprintf("$f - $t")) if ($t > $f);
	}
	return join(", ", @r);
}

#part1

$part1 = part1w(2026, @lines);
printf("part1 = $part1\n");

$part2 = part2w(2026);

my $used = time - $start;

printf("%s\n%s\n", $part1, $part2);
printf("Used %5.3fms\n",$used*1000);
