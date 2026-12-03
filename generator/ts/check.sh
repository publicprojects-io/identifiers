#!/bin/sh
# Type-check and test generated TypeScript packages against one shared toolchain install
# (node_modules is symlinked in for the run and removed afterwards).
# Usage: generator/ts/check.sh TOOLS_DIR package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
if [ "${1:-}" = "--one" ]; then
    tools=$2; pkg=${3%/}
    log=$(mktemp)
    build=$(mktemp -d)
    ln -sfn "$tools/node_modules" "$pkg/node_modules"
    if (cd "$pkg" && node_modules/.bin/tsc -p tsconfig.json >"$log" 2>&1 \
          && node_modules/.bin/tsc -p tsconfig.build.json --outDir "$build" >>"$log" 2>&1 \
          && node_modules/.bin/vitest run --reporter=dot >>"$log" 2>&1); then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(sed -n '1,25p' "$log")"
    fi
    rm -f "$pkg/node_modules"; rm -rf "$build" "$log"
    exit $status
fi
tools=$(cd "$1" && pwd); shift
if [ "$#" -eq 0 ]; then
    echo "packages failing: 0 of 0"
    exit 0
fi
result=$(for pkg in "$@"; do printf '%s\n' "$pkg"; done | xargs -P "${JOBS:-6}" -I{} sh "$self" --one "$tools" {})
fails=$(printf '%s\n' "$result" | grep -v '^OK ' || true)
[ -n "$fails" ] && printf '%s\n' "$fails"
ok=$(printf '%s\n' "$result" | grep -c '^OK ' || true)
fail=$(($# - ok))
echo "packages failing: $fail of $#"
[ "$fail" -eq 0 ]
