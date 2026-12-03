#!/bin/sh
# Build (warnings as errors), test (plain and under AddressSanitizer and UBSan) and clean
# generated C packages; also build each with CMake when cmake is available, and check that the
# public header compiles on its own as C and as C++.
# Usage: generator/c/check.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    cmake_ok=$(command -v cmake >/dev/null 2>&1 && echo 1 || echo 0)
    log=$(mktemp)
    lib=$(basename "$pkg" | sed 's/-with-c$//; s/-c$//; s/-/_/g')
    ok=1
    # One retry: the host compiler occasionally fails transiently ("daemon compilation did not
    # complete"); a real error fails both times.
    make -C "$pkg" -s test >"$log" 2>&1 || { make -C "$pkg" -s clean >/dev/null 2>&1; make -C "$pkg" -s test >"$log" 2>&1; } || ok=0
    if [ $ok = 1 ]; then
        printf '#include "%s.h"\n' "$lib" | cc -std=c11 -Wall -Wextra -Wpedantic -Werror -I"$pkg/include" -x c -fsyntax-only - >>"$log" 2>&1 || ok=0
        printf '#include "%s.h"\n' "$lib" | c++ -std=c++17 -Wall -Wextra -Werror -I"$pkg/include" -x c++ -fsyntax-only - >>"$log" 2>&1 || ok=0
    fi
    if [ $ok = 1 ] && [ "$cmake_ok" = 1 ]; then
        { cmake -S "$pkg" -B "$pkg/build/cmake" -DCMAKE_BUILD_TYPE=Release &&
          cmake --build "$pkg/build/cmake" &&
          ctest --test-dir "$pkg/build/cmake" --output-on-failure; } >>"$log" 2>&1 || ok=0
    fi
    if [ $ok = 1 ]; then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(head -25 "$log")"
    fi
    make -C "$pkg" -s clean >/dev/null 2>&1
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
