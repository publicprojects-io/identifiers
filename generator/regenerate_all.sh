#!/bin/sh
# Regenerate all 15 language packages, the language-neutral specifications, and all READMEs.
# Pass one or more slugs/def-names to regenerate only those identifiers (skips READMEs).
# Usage: generator/regenerate_all.sh [slug-or-def-name ...]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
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
