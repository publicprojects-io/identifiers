#!/bin/sh
# Regenerate all 15 language packages, the language-neutral specifications, and all READMEs.
# Pass one or more slugs or crate names to regenerate only those identifiers (skips READMEs).
# Set IDENTIFIERS_ROOT to one identifier's repository to regenerate only that repository.
# Usage: generator/regenerate_all.sh [slug-or-crate ...]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=${IDENTIFIERS_ROOT:-$(cd "$here/.." && pwd)}
cd "$root"
export PYTHONDONTWRITEBYTECODE=1

python3 -I -B "$here/generate.py" "$@"
for lang in c cpp csharp elixir go java javascript kotlin php python ruby swift ts zig; do
    python3 -I -B "$here/$lang/generate_$lang.py" "$@"
done
python3 -I -B "$here/specifications/generate_specifications.py" "$@"
if [ "$#" -eq 0 ]; then
    python3 -I -B "$here/generate_readmes.py"
fi
