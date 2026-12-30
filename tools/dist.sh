#!/usr/bin/env bash
# tools/dist.sh: package a release zip: dist/xampl-VERSION-windows-x64.zip
# Contains bin/xampl.exe, std/, examples/, docs/, README.md, AGENTS.md. Run tools/build.sh first.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
ver="$(grep -o 'version: "[^"]*"' "$root/boot/package.blood" | cut -d'"' -f2)"
name="xampl-$ver-windows-x64"
out="$root/dist/$name"
rm -rf "$out" "$out.zip"
mkdir -p "$out/bin"
cp "$root/bin/xampl.exe" "$out/bin/"
cp -r "$root/std" "$root/examples" "$root/docs" "$out/"
cp "$root/README.md" "$root/AGENTS.md" "$out/"
(cd "$root/dist" && powershell -NoProfile -Command "Compress-Archive -Path '$name' -DestinationPath '$name.zip' -Force")
echo "dist/$name.zip"
