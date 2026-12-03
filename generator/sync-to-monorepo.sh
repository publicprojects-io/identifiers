#!/bin/sh
# Copy each generated Rust crate and TypeScript package, as a standalone project, into the
# Public Projects monorepo as <crate>-with-rust/ and <crate>-with-typescript/. Build output is
# not copied. Files the generator no longer writes are removed from the copy (--delete), so the
# copy always matches the generated package.
# Usage: generator/sync-to-monorepo.sh [monorepo-dir]
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
dest=${1:-"$HOME/git/publicprojects-io/publicprojects"}
mkdir -p "$dest"
n_rust=0
for crate in "$here"/*/*-rust/; do
    [ -d "$crate" ] || continue
    name=$(basename "$crate" -rust)
    rsync -a --delete --exclude .DS_Store --exclude /target "$crate" "$dest/$name-with-rust/"
    n_rust=$((n_rust+1))
done
echo "synced $n_rust Rust crates to $dest"
n_ts=0
for pkg in "$here"/*/*-typescript/; do
    [ -d "$pkg" ] || continue
    name=$(basename "$pkg" -typescript)
    rsync -a --delete --exclude .DS_Store --exclude /node_modules --exclude /dist --exclude /package-lock.json --exclude /pnpm-lock.yaml "$pkg" "$dest/$name-with-typescript/"
    n_ts=$((n_ts+1))
done
echo "synced $n_ts TypeScript packages to $dest"
