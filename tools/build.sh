#!/usr/bin/env bash
# tools/build.sh: build bin/xampl from the Blood boot engine.
# Checks and tests the engine first. Needs Blood on PATH (and clang on Windows, via BLOOD_CC).
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$root/bin"
command -v python >/dev/null && python "$root/tools/gen_guide.py"
cd "$root/boot"
blood check
blood test
ext=""; case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) ext=".exe";; esac
blood build xampl.main -o "$root/bin/xampl$ext" --release --opt 3
echo "built bin/xampl$ext"
