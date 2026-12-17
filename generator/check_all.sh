#!/bin/sh
# Run verification across generators, specifications, 15-language differential tests, and (unless
# --fast is passed) every per-language check suite.
# Usage: generator/check_all.sh [--fast]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
cd "$root"
export PYTHONDONTWRITEBYTECODE=1

fast=0
if [ "${1:-}" = "--fast" ]; then
    fast=1
    shift
fi
if [ "$#" -ne 0 ]; then
    echo "Usage: generator/check_all.sh [--fast]" >&2
    exit 2
fi

cleanup_ts=""
cleanup_py=""
cleanup_work=""
cleanup() {
    [ -n "$cleanup_ts" ] && rm -rf "$cleanup_ts"
    [ -n "$cleanup_py" ] && rm -rf "$cleanup_py"
    [ -n "$cleanup_work" ] && rm -rf "$cleanup_work"
    rm -rf "$root/target" "$root/.ruff_cache" "$root/.mypy_cache"
    find "$here" -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true
}
trap cleanup EXIT INT TERM

if ! command -v pnpm >/dev/null 2>&1 && [ -x "$HOME/Library/pnpm/pnpm" ]; then
    PATH="$HOME/Library/pnpm:$PATH"
    export PATH
fi

step() {
    printf '\n=== %s ===\n' "$1"
}

step "Generator unit tests"
python3 -I -B "$here/test_generators.py"

step "Language-neutral specifications"
"$here/specifications/check.sh"

step "Differential test: Rust vs TypeScript"
python3 -I -B "$here/difftest.py"

step "Differential tests: Rust vs all 13 remaining languages"
cleanup_work=$(mktemp -d)
python3 -I -B "$here/difftest_langs.py" --work "$cleanup_work" \
    --lang c,cpp,csharp,elixir,go,java,javascript,kotlin,php,python,ruby,swift,zig

if [ "$fast" -eq 1 ]; then
    exit 0
fi

if [ -z "${TS_TOOLS:-}" ] || [ ! -x "$TS_TOOLS/node_modules/.bin/tsc" ]; then
    cleanup_ts=$(mktemp -d)
    TS_TOOLS=$cleanup_ts
    (cd "$TS_TOOLS" && echo '{"private":true}' >package.json \
        && pnpm add --silent --save-dev "typescript@7.0.2" "vitest@5.1.2" "@types/node@26.6.11")
fi

if [ -z "${PYTOOLS:-}" ]; then
    need_py=0
    if ! command -v ruff >/dev/null 2>&1 || ! command -v mypy >/dev/null 2>&1 || ! command -v pytest >/dev/null 2>&1; then
        need_py=1
    elif ! mypy --no-error-summary --python-version 3.10 -c "import pytest" >/dev/null 2>&1; then
        need_py=1
    fi
    if [ "$need_py" -eq 1 ]; then
        py310_plus=""
        for cand in /opt/homebrew/bin/python3.12 /opt/homebrew/bin/python3.13 /opt/homebrew/bin/python3.14 /opt/homebrew/bin/python3.11 /opt/homebrew/bin/python3.10 "$(command -v python3 || true)"; do
            [ -x "$cand" ] || continue
            if "$cand" -I -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)" 2>/dev/null; then
                py310_plus=$cand
                break
            fi
        done
        if [ -z "$py310_plus" ]; then
            echo "check_all.sh: Python 3.10+ required for Python package checks" >&2
            exit 2
        fi
        cleanup_py=$(mktemp -d)
        "$py310_plus" -m venv "$cleanup_py"
        "$cleanup_py/bin/pip" install -q pytest mypy ruff
        PYTOOLS=$cleanup_py
        PYTHON=$cleanup_py/bin/python
        export PYTOOLS PYTHON
    fi
fi

step "Rust"
"$here/check_rust.sh" */implementations/rust

for lang in c cpp csharp elixir go java kotlin php python ruby swift zig; do
    step "$lang"
    "$here/$lang/check.sh" */implementations/"$lang"
done

step "typescript"
"$here/ts/check.sh" "$TS_TOOLS" */implementations/typescript

step "javascript"
JS_TOOLS="$TS_TOOLS" "$here/javascript/check.sh" */implementations/javascript
