#!/usr/bin/env bash
# tools/conform.sh: run the conformance suite (conformance/*.halo) against bin/xampl.
# Each file states what it expects in #! lines (see conformance/README.lore): check errors (err),
# printed lines (out), a runtime stop (stop), and native = the built program must print the same
# as `xampl run` (a differential test of interpreter vs native compiler). Exits 1 on any mismatch.
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
x="$root/bin/xampl"; [ -x "$x.exe" ] && x="$x.exe"
tmp="${TMPDIR:-/tmp}/xampl-conform.$$"; mkdir -p "$tmp"
pass=0; fail=0
for f in "$root"/conformance/*.halo; do
  name="${f#$root/}"; why=""
  want_err="$(grep -E '^#! err ' "$f" | awk '{print $3" "$4}' | sort)"
  want_out="$(grep -E '^#! out' "$f" | sed -E 's/^#! out ?//')"
  want_stop="$(grep -E '^#! stop ' "$f" | awk '{print $3}')"
  native=0; grep -qE '^#! native' "$f" && native=1
  got_err="$("$x" check "$f" --no-cache 2>&1 | grep -oE '^error X[0-9]+: line [0-9]+' | awk '{gsub(":","",$2); print $2" "$4}' | sort)"
  if [ "$want_err" != "$got_err" ]; then why="check errors: want [$(echo $want_err)] got [$(echo $got_err)]"; fi
  if [ -z "$why" ] && [ -z "$want_err" ]; then
    out="$("$x" run "$f" 2>"$tmp/err")"; code=$?
    if [ -n "$want_stop" ]; then
      t="$("$x" test "$f" 2>&1)"
      grep -q "$want_stop" "$tmp/err" || echo "$t" | grep -q "$want_stop" || why="want stop $want_stop, got: $(head -1 "$tmp/err")"
    else
      [ $code -ne 0 ] && why="run failed: $(head -1 "$tmp/err")"
      if [ -z "$why" ] && [ -n "$want_out" ] && [ "$out" != "$want_out" ]; then why="output: want [$want_out] got [$out]"; fi
      if [ -z "$why" ]; then
        t="$("$x" test "$f" 2>&1)" || why="proofs: $(echo "$t" | grep -E 'FAIL|error' | head -2)"
      fi
      if [ -z "$why" ] && [ $native -eq 1 ]; then
        "$x" build "$f" -o "$tmp/n.exe" >/dev/null 2>"$tmp/berr" || why="native build: $(head -1 "$tmp/berr")"
        if [ -z "$why" ]; then
          nout="$("$tmp/n.exe" 2>&1)"
          [ "$nout" != "$out" ] && why="native differs: run [$out] native [$nout]"
        fi
      fi
    fi
  fi
  if [ -z "$why" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $name: $why"; fi
done
rm -rf "$tmp"
echo "conformance: $pass passed, $fail failed"
[ $fail -eq 0 ]
