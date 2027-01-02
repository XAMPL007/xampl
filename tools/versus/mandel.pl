my $n = 400; my $c = 0;
for my $y (0 .. $n - 1) { for my $x (0 .. $n - 1) {
  my $cr = 2.0 * $x / $n - 1.5; my $ci = 2.0 * $y / $n - 1.0; my ($zr, $zi, $i) = (0.0, 0.0, 0);
  while ($i < 100 && $zr * $zr + $zi * $zi < 4.0) { my $t = $zr * $zr - $zi * $zi + $cr; $zi = 2.0 * $zr * $zi + $ci; $zr = $t; $i++ }
  $c++ if $i == 100 } }
print "$c\n";
