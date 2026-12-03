#!/bin/sh
# Check generated Ruby gems: every Ruby file must compile without warnings (ruby -wc), the
# minitest suite must pass with warnings enabled and print no warning, and the gem must build.
# Usage: generator/ruby/check.sh package-dir...
# Needs ruby (3.0 or later), minitest and gem on PATH. Leaves no build output in the packages.
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    log=$(mktemp)
    if (cd "$pkg" \
        && for f in $(find . -name '*.rb' -o -name '*.gemspec' -o -name Rakefile | sort); do
            out=$(ruby -wc "$f" 2>&1) || { echo "$out"; exit 1; }
            [ "$out" = "Syntax OK" ] || { echo "$f: $out"; exit 1; }
        done >"$log" 2>&1 \
        && ruby -w -Ilib -Itest -e 'ARGV.each { |f| require File.expand_path(f) }' test/test_*.rb >>"$log" 2>&1 \
        && ! grep -q 'warning:' "$log" \
        && gem build --quiet ./*.gemspec >>"$log" 2>&1 \
        && ! grep -q 'WARNING' "$log"); then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(grep -v '^Syntax OK$' "$log" | head -40)"
    fi
    rm -f "$log" "$pkg"/*.gem
    rm -rf "$pkg/pkg" "$pkg/.yardoc" "$pkg/doc"
    exit $status
fi
for tool in ruby gem; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "check.sh: $tool not found" >&2
        exit 2
    fi
done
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
