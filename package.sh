#!/bin/sh
# Builds dist/SpecSet-<version>.zip with a single SpecSet/ folder at the top,
# whatever this repository's folder is called.
set -e
cd "$(dirname "$0")"
version=$(sed -n 's/^## Version: *//p' SpecSet.toc | tr -d '\r')
out="dist/SpecSet-$version.zip"
stage="dist/stage"
rm -rf "$stage" "$out"
mkdir -p "$stage/SpecSet"
cp SpecSet.toc SpecSet.lua README.md LICENSE "$stage/SpecSet/"
(cd "$stage" && zip -X -q -r "../SpecSet-$version.zip" SpecSet)
rm -rf "$stage"
echo "Built $out"
