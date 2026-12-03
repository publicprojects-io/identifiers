#!/bin/sh
# Build and test generated C++ packages: `make test` (strict warnings as errors, plus clang's
# -Wdocumentation when the compiler is clang; then the AddressSanitizer and UBSan build), then
# the CMake build and ctest. Build output is removed afterwards. Packages run in parallel
# (JOBS, default 8).
# Usage: generator/cpp/check.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    extra=""
    if ${CXX:-c++} --version 2>/dev/null | grep -q clang; then extra="-Wdocumentation"; fi
    log=$(mktemp)
    if (cd "$pkg" && make -s test EXTRA_CXXFLAGS="$extra" \
        && cmake -S . -B build/cmake -DCMAKE_BUILD_TYPE=Debug \
        && cmake --build build/cmake \
        && ctest --test-dir build/cmake --output-on-failure) >"$log" 2>&1; then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(grep -E -i 'error|fail|want|threw' "$log" | head -25)"
    fi
    rm -f "$log"; rm -rf "$pkg/build"
    exit $status
fi
if [ "$#" -eq 0 ]; then
    echo "packages failing: 0 of 0"
    exit 0
fi
result=$(for pkg in "$@"; do printf '%s\n' "$pkg"; done | xargs -P "${JOBS:-8}" -I{} sh "$self" --one {})
fails=$(printf '%s\n' "$result" | grep -v '^OK ')
[ -n "$fails" ] && printf '%s\n' "$fails"
ok=$(printf '%s\n' "$result" | grep -c '^OK ')
fail=$(($# - ok))
echo "packages failing: $fail of $#"
[ "$fail" -eq 0 ]
