#!/bin/sh
# Lint, format-check, type-check and test generated Python packages, and check that each
# package imports under Python 3.10 (its minimum version) when python3.10 is available, else that
# its source parses as Python 3.10.
# Usage: generator/python/check.sh package-dir...
# Needs ruff, mypy and pytest (with Python 3.10 or later): on PATH, or in $PYTOOLS/bin (a
# virtualenv holding them). Leaves no caches or build output in the packages.
set -u
self=$(cd "$(dirname "$0")" && pwd)/check.sh
export PYTHONDONTWRITEBYTECODE=1
if [ "${1:-}" = "--one" ]; then
    pkg=${2%/}
    cache=$(mktemp -d)
    log=$(mktemp)
    if (cd "$pkg" \
        && ruff check --no-cache --output-format concise . >"$log" 2>&1 \
        && ruff format --no-cache --check --quiet . >>"$log" 2>&1 \
        && mypy --cache-dir "$cache/mypy" --no-error-summary --python-version 3.10 --python-executable "$PYTHON" >>"$log" 2>&1 \
        && pytest -q -p no:cacheprovider >>"$log" 2>&1 \
        && if [ -n "${PY310:-}" ]; then
            "$PY310" -I -c 'import importlib, os, sys
sys.path.insert(0, "src")
importlib.import_module(next(d for d in os.listdir("src") if os.path.isfile(f"src/{d}/__init__.py")))' >>"$log" 2>&1
        else
            "$PYTHON" -I -c 'import ast, sys
for p in sys.argv[1:]:
    ast.parse(open(p, encoding="utf-8").read(), p, feature_version=(3, 10))' src/*/__init__.py >>"$log" 2>&1
        fi); then
        status=0
        printf 'OK %s\n' "$(basename "$pkg")"
    else
        status=1
        printf 'FAIL %s\n%s\n' "$(basename "$pkg")" "$(head -40 "$log")"
    fi
    rm -f "$log"
    rm -rf "$cache"
    find "$pkg" \( -name __pycache__ -o -name .mypy_cache -o -name .pytest_cache -o -name .ruff_cache \) -prune -exec rm -rf {} +
    exit $status
fi
if [ -n "${PYTOOLS:-}" ]; then
    PATH="$PYTOOLS/bin:$PATH"
    export PATH
fi
PYTHON=${PYTHON:-$(command -v python3 || command -v python || true)}
if [ -z "$PYTHON" ]; then
    echo "check.sh: python3/python not found" >&2
    exit 2
fi
for tool in ruff mypy pytest; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "check.sh: $tool not found; put it on PATH or set PYTOOLS to a virtualenv holding ruff, mypy and pytest" >&2
        exit 2
    fi
done
PY310=$(command -v python3.10 || true)
export PYTHON PY310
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
