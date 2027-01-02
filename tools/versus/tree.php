<?php function make($d) { if ($d == 0) return []; return [make($d - 1), make($d - 1)]; }
function count_t($t) { if (count($t) == 0) return 1; return 1 + count_t($t[0]) + count_t($t[1]); }
$s = 0; for ($i = 0; $i < 8; $i++) $s += count_t(make(16)); echo $s, "\n";
