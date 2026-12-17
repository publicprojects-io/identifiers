#!/bin/sh
# Copy every identifier directory (the content of that identifier's own repository: identifier.toml,
# defs/, implementations/, specifications/, README.md, .github/, licences) into the Public Projects
# monorepo as <crate>/, and regenerate the monorepo's root README. Build output is not copied.
# Files the generators no longer write are removed from the copy (--delete).
# Usage: generator/sync-langs-to-monorepo.sh [monorepo-dir]
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
dest=${1:-"$HOME/git/publicprojects-io/publicprojects"}
mkdir -p "$dest"
n=0
for ident in "$here"/*/identifier.toml; do
    [ -f "$ident" ] || continue
    dir=$(dirname "$ident")
    crate=$(basename "$dir")
    rsync -a --delete --exclude .DS_Store --exclude bin/ --exclude obj/ --exclude TestResults/ \
        --exclude target/ --exclude Cargo.lock --exclude _build/ --exclude deps/ --exclude build/ \
        --exclude node_modules/ --exclude dist/ --exclude package-lock.json --exclude pnpm-lock.yaml \
        --exclude vendor/ --exclude .build/ --exclude .swiftpm/ --exclude .gradle/ --exclude .kotlin/ \
        --exclude __pycache__ --exclude .pytest_cache --exclude .mypy_cache --exclude .ruff_cache \
        --exclude '*.gem' --exclude zig-out/ --exclude .zig-cache/ \
        "$dir/" "$dest/$crate/"
    n=$((n+1))
done
echo "synced $n identifier directories to $dest"
PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$here/generator/generate_readmes.py" --monorepo-readme "$dest/README.md"
