<?php $n = 150; $a = []; $b = []; for ($i = 0; $i < $n * $n; $i++) { $a[] = $i % 7; $b[] = $i % 5; } $s = 0;
for ($i = 0; $i < $n; $i++) for ($j = 0; $j < $n; $j++) { $t = 0; for ($k = 0; $k < $n; $k++) $t += $a[$i * $n + $k] * $b[$k * $n + $j]; $s += $t; } echo $s, "\n";
