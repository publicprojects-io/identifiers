#!/bin/sh
# Check generated specification packages: Markdown (front matter, links, anchors, tables, no
# TODO), algorithm fragments, test-vectors.json against spec/test-vectors.md, and every vector
# against the Rust crates (throwaway runner in target/spec-check).
# Usage: generator/specifications/check.sh [<crate>/specifications ...]   (default: every identifier)
# Prints `packages failing: X of N`.
set -u
here=$(cd "$(dirname "$0")" && pwd)
exec python3 -I "$here/check_specifications.py" "$@"
