#!/bin/sh
# Build (warnings as errors) and test generated Swift packages, then remove their build output.
# Packages are checked in parallel, JOBS at a time (default 4), because Swift builds are slow.
# Usage: generator/swift/check.sh package-dir...
set -u
if [ "${1:-}" = "--one" ]; then
    # Internal: check one package ($3), writing NAME.ok or NAME.fail into the results dir ($2).
    results=$2; pkg=${3%/}; name=$(basename "$(dirname "$(dirname "$pkg")")"); log="$results/$name.log"
    if (cd "$pkg" && swift build --build-tests -Xswiftc -warnings-as-errors >"$log" 2>&1 \
        && swift test --skip-build >>"$log" 2>&1); then
        : >"$results/$name.ok"
    else
        { echo "FAIL $name"; grep -E "error:|failed|XCTAssert" "$log" | head -25; } >"$results/$name.fail"
    fi
    rm -rf "$pkg/.build" "$pkg/.swiftpm"
    exit 0
fi
if [ "$#" -eq 0 ]; then
    echo "packages failing: 0 of 0"
    exit 0
fi
results=$(mktemp -d)
for pkg in "$@"; do printf '%s\0' "$pkg"; done | xargs -0 -n 1 -P "${JOBS:-4}" "$0" --one "$results"
ok=$(ls "$results" | grep -c '\.ok$' || true)
fail=$(($# - ok))
cat "$results"/*.fail 2>/dev/null
rm -rf "$results"
echo "packages failing: $fail of $#"
[ "$fail" -eq 0 ]
