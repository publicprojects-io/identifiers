#!/bin/sh
# Build (warnings as errors) and test generated C# packages, then remove build output.
# Usage: generator/csharp/check.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    log=$(mktemp)
    if (cd "$pkg" && dotnet test -nologo -v q >"$log" 2>&1); then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(grep -E "error|Failed|Assert" "$log" | sort -u | head -25)"
    fi
    rm -f "$log"; find "$pkg" -type d \( -name bin -o -name obj -o -name TestResults \) -prune -exec rm -rf {} +
    exit $status
fi
if [ "$#" -eq 0 ]; then
    echo "packages failing: 0 of 0"
    exit 0
fi
result=$(for pkg in "$@"; do printf '%s\n' "$pkg"; done | xargs -P "${JOBS:-4}" -I{} sh "$self" --one {})
fails=$(printf '%s\n' "$result" | grep -v '^OK ' || true)
[ -n "$fails" ] && printf '%s\n' "$fails"
ok=$(printf '%s\n' "$result" | grep -c '^OK ' || true)
fail=$(($# - ok))
echo "packages failing: $fail of $#"
[ "$fail" -eq 0 ]
