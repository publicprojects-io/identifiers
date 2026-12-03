#!/bin/sh
# Copy every generated language package and specification package, as a standalone project, into
# the Public Projects monorepo as <crate>-with-<lang>/ and <crate>-with-specifications/. Build
# output is not copied. Files the generators no longer write are removed from the copy (--delete).
# Usage: generator/sync-langs-to-monorepo.sh [monorepo-dir]
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
dest=${1:-"$HOME/git/publicprojects-io/publicprojects"}
mkdir -p "$dest"
for lang in rust typescript csharp java go python javascript elixir c cpp php swift kotlin ruby zig; do
    n=0
    for pkg in "$here"/*/*-"$lang"/; do
        [ -d "$pkg" ] || continue
        crate=$(basename "$pkg" "-$lang")
        if [ "$lang" = "rust" ]; then
            rsync -a --delete --exclude .DS_Store --exclude /target "$pkg" "$dest/$crate-with-$lang/"
        else
            rsync -a --delete --exclude .DS_Store --exclude bin/ --exclude obj/ --exclude TestResults/ --exclude /target --exclude /Cargo.lock --exclude /_build --exclude /deps --exclude /build --exclude /node_modules --exclude /dist --exclude /package-lock.json --exclude /pnpm-lock.yaml --exclude /vendor --exclude /.build --exclude /.swiftpm --exclude /.gradle --exclude /.kotlin --exclude __pycache__ --exclude .pytest_cache --exclude .mypy_cache --exclude .ruff_cache --exclude '*.gem' --exclude /zig-out --exclude /.zig-cache \
                "$pkg" "$dest/$crate-with-$lang/"
        fi
        n=$((n+1))
    done
    echo "synced $n $lang packages to $dest"
done
if [ -d "$here/specifications" ]; then
    n=0
    for pkg in "$here"/specifications/*-with-specifications/; do
        [ -d "$pkg" ] || continue
        name=$(basename "$pkg")
        rsync -a --delete --exclude .DS_Store "$pkg" "$dest/$name/"
        n=$((n+1))
    done
    echo "synced $n specifications packages to $dest"
fi
PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$here/generator/generate_readmes.py" --monorepo-readme "$dest/README.md"
