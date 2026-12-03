#!/bin/sh
# Check generated JavaScript packages: syntax (node --check), types (tsc --checkJs --strict over
# the JSDoc, the hand-written src/index.d.ts and the tests, which are checked against it), the
# runtime exports against the declared ones, and the tests (node --test).
#
# The packages have no dependencies, not even development ones. TypeScript and @types/node are
# used only here, from $JS_TOOLS (a directory with node_modules/.bin/tsc) when it is set,
# otherwise from a temporary install that is removed afterwards.
# Usage: generator/javascript/check.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    tsc=$JS_TOOLS/node_modules/.bin/tsc
    log=$(mktemp)
    if (cd "$pkg" \
          && for f in src/*.js test/*.js; do node --check "$f" || exit 1; done \
          && "$tsc" --noEmit --allowJs --checkJs --strict --target es2022 --lib es2022 \
               --module nodenext --moduleResolution nodenext \
               --typeRoots "$JS_TOOLS/node_modules/@types" --types node \
               --noUnusedLocals --noUnusedParameters --noImplicitReturns --noImplicitOverride \
               --noFallthroughCasesInSwitch --noUncheckedIndexedAccess --exactOptionalPropertyTypes \
               --allowUnreachableCode false --allowUnusedLabels false \
               src/index.js test/index.test.js test/readme.test.js \
          && node --input-type=module -e '
               import { readFileSync } from "node:fs";
               const runtime = Object.keys(await import(process.cwd() + "/src/index.js")).sort();
               const declared = [...readFileSync("src/index.d.ts", "utf8")
                   .matchAll(/^export declare (?:function|class|const) (\w+)/gm)].map((m) => m[1]).sort();
               if (runtime.join() !== declared.join()) {
                   console.error("exports differ: runtime", runtime, "declared", declared);
                   process.exit(1);
               }' \
          && node --test --test-reporter=dot) >"$log" 2>&1; then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(head -40 "$log")"
    fi
    rm -f "$log"
    exit $status
fi
TS_VERSION=7.0.2
TYPES_NODE_VERSION=26.6.11
cleanup_tools=""
if [ -z "${JS_TOOLS:-}" ] || [ ! -x "$JS_TOOLS/node_modules/.bin/tsc" ]; then
    JS_TOOLS=$(mktemp -d)
    cleanup_tools=$JS_TOOLS
    (cd "$JS_TOOLS" && echo '{"private":true}' >package.json \
        && pnpm add --silent --save-dev "typescript@$TS_VERSION" "@types/node@$TYPES_NODE_VERSION") \
        || { rm -rf "$cleanup_tools"; echo "could not install TypeScript"; exit 2; }
fi
JS_TOOLS=$(cd "$JS_TOOLS" && pwd)
export JS_TOOLS
if [ "$#" -eq 0 ]; then
    [ -n "$cleanup_tools" ] && rm -rf "$cleanup_tools"
    echo "packages failing: 0 of 0"
    exit 0
fi
result=$(for pkg in "$@"; do printf '%s\n' "$pkg"; done | xargs -P "${JOBS:-6}" -I{} sh "$self" --one {})
[ -n "$cleanup_tools" ] && rm -rf "$cleanup_tools"
fails=$(printf '%s\n' "$result" | grep -v '^OK ' || true)
[ -n "$fails" ] && printf '%s\n' "$fails"
ok=$(printf '%s\n' "$result" | grep -c '^OK ' || true)
fail=$(($# - ok))
echo "packages failing: $fail of $#"
[ "$fail" -eq 0 ]
