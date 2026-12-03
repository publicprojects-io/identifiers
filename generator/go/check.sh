#!/bin/sh
# Check formatting, vet and test generated Go modules.
# Usage: generator/go/check.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    log=$(mktemp)
    if (cd "$pkg" && test -z "$(gofmt -l .)" && go vet ./... >"$log" 2>&1 && go test ./... >>"$log" 2>&1); then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$((cd "$pkg" && gofmt -l .); head -25 "$log")"
    fi
    rm -f "$log"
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
