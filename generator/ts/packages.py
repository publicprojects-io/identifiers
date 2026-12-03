#!/usr/bin/env python3
"""Print the TypeScript package directories for the given Rust def files (or all)."""
import re, sys
from pathlib import Path
here = Path(__file__).resolve().parent
sys.path.insert(0, str(here.parent)); sys.path.insert(0, str(here))
import generate as rs  # noqa: E402
import generate_ts as ts  # noqa: E402
names = ts.rust_def_names()
files = [Path(a).name for a in sys.argv[1:]]
wanted = set()
for path in sorted((rs.HERE / "defs").glob("*.rs")):
    if files and path.name not in files:
        continue
    wanted |= set(re.findall(r"^// ==== (\S+)", path.read_text(encoding="utf-8"), flags=re.M))
for slug, name in sorted(names.items()):
    if name in wanted:
        crate = rs.NAME_OVERRIDES.get(slug, slug)
        print(rs.ROOT / crate / f"{crate}-typescript")
