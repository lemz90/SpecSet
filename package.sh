#!/bin/sh
# Builds dist/SpecGear-<version>.zip with a single SpecGear/ folder at the top.
set -e
cd "$(dirname "$0")"
version=$(sed -n 's/^## Version: *//p' SpecGear.toc | tr -d '\r')
out="dist/SpecGear-$version.zip"
mkdir -p dist
rm -f "$out"
cd ..
zip -X -q "SpecGear/$out" SpecGear/SpecGear.toc SpecGear/SpecGear.lua SpecGear/README.md SpecGear/LICENSE
echo "Built $out"
