"""What the Rust def sections say, for the specification generator and its checker.

Reads each identifier's defs/rust.rs (through generate.py) and answers, for each def section: the error
kinds its validator can report, the shared helpers and private functions it calls, and whether
it defines a custom `compact` or a public advisory function. Also lints the hand-written
algorithm fragments (each identifier's defs/algorithm.md) against those facts.
"""

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

DEFAULT_COMPACT = "fn compact(value: &str) -> String { strip_separators(value) }"


def def_sections():
    """{def name: meta} in file order, meta as generate.load_defs gives it, plus 'file'."""
    out = {}
    for path in rs.def_files("rust.rs"):
        names = re.findall(r"^// ==== (\S+)", path.read_text(encoding="utf-8"), flags=re.M)
        for name in names:
            out[name] = {"file": f"{path.parent.parent.name}/defs/{path.name}"}
    defs = rs.load_defs()
    names = lc.ts.rust_def_names()
    for slug, name in names.items():
        out[name].update(defs[slug])
    return out


def facts(meta):
    """Error kinds, direct shared helpers, private functions, custom compact, public functions."""
    helpers, order = rs.load_helpers()
    code = meta["code"]
    full = code + ("" if "fn compact(" in code else DEFAULT_COMPACT)
    nc = rs.strip_comments(code)
    defined = re.findall(r"^\s*(?:pub\s+)?fn\s+(\w+)", nc, flags=re.M)
    return {
        "errors": rs.reachable_errors(full, helpers, order),
        "helpers": [n for n in order if re.search(rf"\b{n}\(", nc)],
        "private": [f for f in defined if f not in ("validate_compact", "compact") and not re.search(rf"^\s*pub\s+fn\s+{f}\b", nc, flags=re.M)],
        "public": re.findall(r"^\s*pub\s+fn\s+(\w+)", nc, flags=re.M),
        "compact": "fn compact(" in code,
    }


def fragment_path(name):
    """The algorithm fragment of a def: defs/algorithm.md in its identifier's directory."""
    return rs.identifier_dir(rs.NAME_OVERRIDES.get(name, name)) / "defs" / "algorithm.md"


def lint_fragment(name, meta, text=None):
    """Problems with an identifier's defs/algorithm.md, as a list of strings (empty when it is fine)."""
    path = fragment_path(name)
    if text is None:
        if not path.exists():
            return [f"{name}: no algorithm file {path.relative_to(rs.ROOT)}"]
        text = path.read_text(encoding="utf-8")
    f = facts(meta)
    out = []
    heads = re.findall(r"^(#+) (.+)$", text, flags=re.M)
    titles = [t.strip() for _, t in heads]
    for h, t in heads:
        if len(h) not in (2, 3):
            out.append(f"{name}: heading level {len(h)} not allowed: {t}")
    if re.search(r"^---\s*$", text.split("\n", 1)[0]):
        out.append(f"{name}: front matter not allowed in a fragment")
    for need in ("Steps", "Pseudocode"):
        if need not in titles:
            out.append(f"{name}: missing ## {need}")
    if titles[:2] != ["Steps", "Pseudocode"] and "Steps" in titles and "Pseudocode" in titles:
        if titles.index("Steps") > titles.index("Pseudocode"):
            out.append(f"{name}: ## Steps must come before ## Pseudocode")
    if f["compact"] and "Custom normalization" not in titles:
        out.append(f"{name}: defines fn compact but has no ## Custom normalization")
    if f["public"] and "Advisory check" not in titles:
        out.append(f"{name}: defines pub fn {', '.join(f['public'])} but has no ## Advisory check")
    for k in f["errors"]:
        if f"`{k}`" not in text:
            out.append(f"{name}: error kind `{k}` reported by the Rust validator is not mentioned")
    for k in lc.KINDS:
        if k not in f["errors"] and re.search(rf"(?<!never )(?<!not )(?<!cannot )\breport `{k}`", text):
            out.append(f"{name}: says it reports `{k}`, which the Rust validator never reports")
    for h in f["helpers"] + f["private"] + f["public"]:
        if not re.search(rf"\b{h}\b", text):
            out.append(f"{name}: the Rust code calls {h} but the fragment never mentions it")
    if "TODO" in text or "TBD" in text:
        out.append(f"{name}: contains TODO/TBD")
    if text.count("```") % 2:
        out.append(f"{name}: unbalanced code fences")
    if "function validate_compact(s)" not in text:
        out.append(f"{name}: pseudocode must define function validate_compact(s)")
    for link in re.findall(r"\]\(([^)]+)\)", text):
        if not (link == "format.md#normalization" or link.startswith("#")):
            out.append(f"{name}: link {link} not allowed in a fragment")
    return out


def lint_all(only=()):
    sections = def_sections()
    problems = []
    for name, meta in sections.items():
        if only and name not in only:
            continue
        problems += lint_fragment(name, meta)
    return problems
