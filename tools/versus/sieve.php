<?php $n = 5000000; $f = array_fill(0, $n + 1, 1); $c = 0;
for ($i = 2; $i <= $n; $i++) if ($f[$i] === 1) { $c++; for ($j = $i * $i; $j <= $n; $j += $i) $f[$j] = 0; } echo $c, "\n";
