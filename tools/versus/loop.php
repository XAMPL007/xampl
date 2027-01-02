<?php function run($n) { $s = 0; for ($i = 0; $i < $n; $i++) $s = $s + $i * 2 % 7; return $s; } echo run(30000000), "\n";
