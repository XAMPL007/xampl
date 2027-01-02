my $n = 150; my (@a, @b); for my $i (0 .. $n * $n - 1) { push @a, $i % 7; push @b, $i % 5 } my $s = 0;
for my $i (0 .. $n - 1) { for my $j (0 .. $n - 1) { my $t = 0; for my $k (0 .. $n - 1) { $t += $a[$i * $n + $k] * $b[$k * $n + $j] } $s += $t } }
print "$s\n";
