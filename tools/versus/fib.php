<?php $k = 2; function fib($n) { global $k; if ($n < $k) return $n; return fib($n - 1) + fib($n - 2); } echo fib(32), "\n";
