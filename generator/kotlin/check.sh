#!/bin/sh
# Compile (all warnings as errors) and test generated Kotlin packages with Maven, then remove target/.
# Usage: generator/kotlin/check.sh package-dir...
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
# Use JAVA_HOME only when it names a JDK directory; fall back to the SDKMAN JDK if installed.
if [ -x "${JAVA_HOME:-}/bin/javac" ]; then
    export JAVA_HOME
elif [ -x "$HOME/.sdkman/candidates/java/current/bin/javac" ]; then
    JAVA_HOME=$HOME/.sdkman/candidates/java/current
    export JAVA_HOME
fi
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    log=$(mktemp)
    if (cd "$pkg" && mvn -q -B verify >"$log" 2>&1); then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(grep -E "ERROR|FAIL|expected|WARNING\] file" "$log" | head -25)"
    fi
    rm -f "$log"; rm -rf "$pkg/target"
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
