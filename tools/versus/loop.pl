sub run { my $n = shift; my $s = 0; for my $i (0 .. $n - 1) { $s = $s + $i * 2 % 7 } return $s }
print run(30000000), "\n";
