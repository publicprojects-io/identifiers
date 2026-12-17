#!/usr/bin/env python3
"""Print the TypeScript package directories for the given slugs or crates (or all)."""
import sys
from pathlib import Path
here = Path(__file__).resolve().parent
sys.path.insert(0, str(here.parent)); sys.path.insert(0, str(here))
import generate as rs  # noqa: E402
only = set(sys.argv[1:])
for slug in sorted(rs.load_identifiers()):
    crate = rs.NAME_OVERRIDES.get(slug, slug)
    if not only or slug in only or crate in only:
        print(rs.package_dir(crate, "typescript"))
