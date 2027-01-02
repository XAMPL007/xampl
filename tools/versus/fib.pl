my $k = 2;
sub fib { my $n = shift; return $n if $n < $k; return fib($n - 1) + fib($n - 2) }
print fib(32), "\n";
