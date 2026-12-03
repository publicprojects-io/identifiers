#!/bin/sh
# Compile (--warnings-as-errors), check formatting and test generated Elixir packages with Mix,
# then remove _build/. Nothing is fetched: the packages have no dependencies.
# Usage: generator/elixir/check.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
export MIX_ENV=test HEX_OFFLINE=1 MIX_OFFLINE=1
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    log=$(mktemp)
    if (cd "$pkg" && mix do compile --warnings-as-errors + format --check-formatted + test --warnings-as-errors >"$log" 2>&1); then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(grep -vE "^\s*$" "$log" | head -40)"
    fi
    rm -f "$log"; rm -rf "$pkg/_build"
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
