#!/usr/bin/env bash
# tools/gate.sh: the speed gate (plan B8). Measures, best of 3 runs each:
#   read    1M-line file, all cores (xampl speed)            edit   one-line edit re-check (cache)
#   same    no-change re-check (cache)                        fib    native fib(30) program, run time
#   powmod  200 powmod on the secp256k1 prime (xampl run)
#   mem     peak MB of a native program that makes 2M text values (a leak makes it grow; Windows)
# and compares with tools/gate.base. A result more than 15% slower than the base fails the gate
# (exit 1): slower code is not merged. `bash tools/gate.sh --save` writes the current numbers as
# the new base (only when a change is meant to be faster, or the machine changed).
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
x="$root/bin/xampl"; [ -x "$x.exe" ] && x="$x.exe"
w="${TMPDIR:-/tmp}/xampl-gate"; mkdir -p "$w"
export XAMPL_CACHE="$w/cache"
big="$w/big1m_v2.xa"
if [ ! -f "$big" ]; then
  awk 'BEGIN { for (i = 0; i < 200000; i++) {
    printf "mem f%d(a, b) {\n    x := a * %d + b / 2\n    on x > 10 { ^ x - 1 }\n    ^ x + \"t\" + 3.5\n}\n", i, i } }' > "$big"
fi
cat > "$w/fib.xa" <<'X'
mem fib(n: num) -> num {
    on n < 2 { ^ n }
    ^ fib(n - 1) + fib(n - 2)
}
say(fib(30))
X
cat > "$w/pm.xa" <<'X'
p := shl(u256(1), 255) * 2 - shl(u256(1), 32) - 977
x := u256(7)
rep i in 0..200 { x <- powmod(x, p - 2, p) }
say(hex(x))
X
ms() { local a b; a=$(date +%s%N); "$@" >/dev/null 2>&1; b=$(date +%s%N); echo $(( (b - a) / 1000000 )); }
best() { local m=999999 t; for _ in 1 2 3; do t=$("$@"); [ "$t" -lt "$m" ] && m=$t; done; echo $m; }
read_ms() { "$x" speed "$big" 2>&1 | tail -1 | awk '{print $2}'; }
"$x" check "$big" >/dev/null 2>&1 || { echo "gate: the 1M-line file has errors"; exit 1; }
same_ms() { ms "$x" check "$big"; }
edit_once() { sed -i '2s/b \/ 2/b \/ 3/; t; 2s/b \/ 3/b \/ 2/' "$big"; ms "$x" check "$big"; }
cat > "$w/mem.xa" <<'X'
mem tag(s: str, i: num) -> str {
    t := s + i
    on i % 2 == 0 { ^ t + "e" }
    ^ t
}
n := 0
last := ""
rep i in 0..2000000 {
    a := tag("k", i)
    last <- a + "x"
    n <- n + len(last)
}
say(n)
X
"$x" build "$w/mem.xa" -o "$w/mem.exe" >/dev/null
mem_mb() { powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$root/tools/peakmem.ps1")" "$(cygpath -w "$w/mem.exe")" | tr -d '\r'; }
"$x" build "$w/fib.xa" -o "$w/fib.exe" >/dev/null
fib_ms() { ms "$w/fib.exe"; }
pm_ms() { ms "$x" run "$w/pm.xa"; }
declare -A now
now[read]=$(best read_ms); now[same]=$(best same_ms); now[edit]=$(best edit_once)
now[fib]=$(best fib_ms); now[powmod]=$(best pm_ms); now[mem]=$(mem_mb)
base="$root/tools/gate.base"
if [ "${1:-}" = "--save" ]; then
  : > "$base"; for k in read same edit fib powmod mem; do echo "$k ${now[$k]}" >> "$base"; done
  echo "gate: base saved"; cat "$base"; exit 0
fi
fail=0
for k in read same edit fib powmod mem; do
  b=$(awk -v k=$k '$1 == k { print $2 }' "$base" 2>/dev/null)
  if [ -z "$b" ]; then printf '%-7s %6s ms   (no base)\n' "$k" "${now[$k]}"; continue; fi
  lim=$(( b * 115 / 100 + 3 ))
  mark=ok; [ "${now[$k]}" -gt "$lim" ] && { mark=SLOWER; fail=1; }
  u=ms; [ "$k" = mem ] && u=MB
  printf '%-7s %6s %s   base %6s %s   %s\n' "$k" "${now[$k]}" "$u" "$b" "$u" "$mark"
done
[ $fail -eq 0 ] && echo "gate: pass" || echo "gate: FAIL (slower than the base)"
exit $fail
