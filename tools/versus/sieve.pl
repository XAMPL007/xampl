my $n = 5000000; my @f; push @f, 1 for 0 .. $n; my $c = 0;
for my $i (2 .. $n) { if ($f[$i] == 1) { $c++; for (my $j = $i * $i; $j <= $n; $j += $i) { $f[$j] = 0 } } }
print "$c\n";
