#!/bin/sh
# Check generated Zig packages: `zig fmt --check`, then `zig build test` in Debug and in
# ReleaseSafe (the unit tests, the worked examples and the README examples). Zig has no warnings:
# an unused variable or parameter is a compile error. Build output (zig-out, .zig-cache) is
# removed afterwards. Packages run in parallel (JOBS, default 6) and share one global cache.
# Usage: generator/zig/check.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
: "${ZIG_GLOBAL_CACHE_DIR:=${TMPDIR:-/tmp}/publicprojects-identifiers-zig-cache}"
export ZIG_GLOBAL_CACHE_DIR
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    log=$(mktemp)
    if (cd "$pkg" && zig fmt --check . \
        && zig build test --summary none \
        && zig build test -Doptimize=ReleaseSafe --summary none) >"$log" 2>&1; then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(grep -E -i 'error|fail|expected|panic|found' "$log" | head -25)"
    fi
    rm -f "$log"; rm -rf "$pkg/zig-out" "$pkg/.zig-cache"
    exit $status
fi
if [ "$#" -eq 0 ]; then
    echo "packages failing: 0 of 0"
    exit 0
fi
mkdir -p "$ZIG_GLOBAL_CACHE_DIR"
result=$(for pkg in "$@"; do printf '%s\n' "$pkg"; done | xargs -P "${JOBS:-6}" -I{} sh "$self" --one {})
fails=$(printf '%s\n' "$result" | grep -v '^OK ')
[ -n "$fails" ] && printf '%s\n' "$fails"
ok=$(printf '%s\n' "$result" | grep -c '^OK ')
fail=$(($# - ok))
echo "packages failing: $fail of $#"
[ "$fail" -eq 0 ]
