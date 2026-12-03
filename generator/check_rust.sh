#!/bin/sh
# Test (unit tests, doctests and README doctests), lint (Clippy pedantic denied) and build
# documentation for generated Rust crates, then remove target/ and Cargo.lock.
# Usage: generator/check_rust.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check_rust.sh
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    log=$(mktemp)
    if (cd "$pkg" \
        && cargo test -q >"$log" 2>&1 \
        && cargo clippy -q --all-targets >>"$log" 2>&1 \
        && RUSTDOCFLAGS="-D warnings" cargo doc -q --no-deps >>"$log" 2>&1); then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(head -30 "$log")"
    fi
    rm -f "$log" "$pkg/Cargo.lock"
    rm -rf "$pkg/target"
    exit $status
fi
if [ "$#" -eq 0 ]; then
    echo "packages failing: 0 of 0"
    exit 0
fi
result=$(for pkg in "$@"; do printf '%s\n' "$pkg"; done | xargs -P "${JOBS:-6}" -I{} sh "$self" --one {})
fails=$(printf '%s\n' "$result" | grep -v '^OK ' || true)
[ -n "$fails" ] && printf '%s\n' "$fails"
ok=$(printf '%s\n' "$result" | grep -c '^OK ' || true)
fail=$(($# - ok))
echo "packages failing: $fail of $#"
[ "$fail" -eq 0 ]
