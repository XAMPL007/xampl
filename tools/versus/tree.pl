sub make { my $d = shift; return [] if $d == 0; return [make($d - 1), make($d - 1)] }
sub count { my $t = shift; return 1 if @$t == 0; return 1 + count($t->[0]) + count($t->[1]) }
my $s = 0; $s += count(make(16)) for 1 .. 8; print "$s\n";
