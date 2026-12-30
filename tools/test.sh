#!/usr/bin/env bash
# tools/test.sh: run every Xampl test in the repo (tests/, std/, examples/, docs/*.lore), then the
# conformance suite (tools/conform.sh), and check that every docs/*.lore has its .md copy up to date.
# Each file is first checked (`xampl check`), then tested. Prints one summary line per file; exits 1 if anything fails. Run tools/build.sh first.
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
x="$root/bin/xampl"; [ -x "$x.exe" ] && x="$x.exe"
fail=0
for f in "$root"/tests/*.xampl "$root"/std/*.xampl "$root"/examples/*.xampl "$root"/docs/*.lore; do
  chk="$("$x" check "$f" 2>&1)" || { echo "$chk"; fail=1; }
  out="$("$x" test "$f" 2>&1)"; code=$?
  printf '%-28s %s\n' "${f#$root/}" "$(echo "$out" | tail -1)"
  [ $code -ne 0 ] && { echo "$out" | grep -E 'FAIL|error' ; fail=1; }
done
for l in "$root"/docs/*.lore "$root"/conformance/*.lore; do
  "$x" lore check "$l" >/dev/null 2>&1 || { "$x" lore check "$l"; fail=1; }
  m="${l%.lore}.md"
  cmp -s "$l" "$m" || { echo "out of date: ${m#$root/} (run: xampl lore md ${l#$root/})"; fail=1; }
done
c="$(bash "$root/tools/conform.sh")" || { echo "$c" | grep FAIL; fail=1; }
echo "$c" | tail -1
exit $fail
