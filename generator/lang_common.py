"""Shared loaders and document templates for the language and specification generators.

Each language generator (generator/<lang>/generate_<lang>.py) takes names, documentation, examples
and worked examples from the Rust definitions through generate.py, so no language can drift from
the Rust crates. From its own def files it takes only the validator code and any extra tests. This
module holds what the generators have in common: reading def and helper files, choosing the
helpers a validator uses, locating package directories, and the language-neutral parts of the
README and spec.

This is generator code only; the generated packages share no code with each other.
"""

import json
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE / "ts"))
import generate as rs  # noqa: E402
import generate_ts as ts  # noqa: E402

ROOT = rs.ROOT
KINDS = [name for name, _, _ in rs.ERRORS]
MESSAGES = {name: text for name, _, text in rs.ERRORS}
AUTHOR = "Joel Parker Henderson"
AUTHOR_EMAIL = "joel@joelparkerhenderson.com"
# Every package of an identifier lives in that identifier's repository, named after its crate.
REPOSITORY = rs.REPOSITORY.replace("{crate}", "{name}")


def repo_url(c):
    """The identifier's own repository, which holds every language package."""
    return rs.REPOSITORY.format(crate=c.crate)


def pkg_url(c, lang):
    """Web page of one language package inside the identifier's repository."""
    return rs.tree_url(c.crate, f"implementations/{lang}")


def blob_url(c, lang, path):
    """Web page of one file of a language package."""
    return f"{repo_url(c)}/blob/main/implementations/{lang}/{path}"


def release_tag(lang):
    """Release tag of one language package: implementations/<lang>/v<version> (Go's subdirectory form)."""
    return f"implementations/{lang}/v{rs.VERSION}"

# Canonical list of generated languages: (dir_suffix, display_name, generator_dir).
LANGUAGES = (
    ("c", "C", "c"),
    ("cpp", "C++", "cpp"),
    ("csharp", "C#", "csharp"),
    ("elixir", "Elixir", "elixir"),
    ("go", "Go", "go"),
    ("java", "Java", "java"),
    ("javascript", "JavaScript", "javascript"),
    ("kotlin", "Kotlin", "kotlin"),
    ("php", "PHP", "php"),
    ("python", "Python", "python"),
    ("ruby", "Ruby", "ruby"),
    ("rust", "Rust", "."),
    ("swift", "Swift", "swift"),
    ("typescript", "TypeScript", "ts"),
    ("zig", "Zig", "zig"),
)


def package_dir(crate, lang, root=None):
    """Directory of one generated package: <crate>/implementations/<lang>/ or <crate>/specifications/."""
    return rs.package_dir(crate, lang, root)


def def_paths(ext):
    """Every identifier's def file for the language with this file extension."""
    return rs.def_files(rs.DEF_FILE[ext])


def load_sections(directory, ext):
    """Def sections by def name: {"code": ..., "tests": ...}, from each identifier's defs/<lang>.<ext>.
    directory is unused; it is kept so the language generators need not change their calls."""
    out = {}
    for path in def_paths(ext):
        for section in re.split(r"^// ==== ", path.read_text(encoding="utf-8"), flags=re.M)[1:]:
            name, body = section.split("\n", 1)
            code, _, tests = body.partition("// TESTS\n")
            out[name.strip()] = {"code": code.strip() + "\n", "tests": tests.strip()}
    return out


def load_helpers(path):
    """Helper snippets by name: (dependencies, code), and their order in the file."""
    helpers, order = {}, []
    text = Path(path).read_text(encoding="utf-8")
    for section in re.split(r"^// ---- ", text, flags=re.M)[1:]:
        header, body = section.split("\n", 1)
        name, _, deps = header.partition(":")
        helpers[name.strip()] = (deps.split(), body.strip() + "\n")
        order.append(name.strip())
    return helpers, order


_STRIP_COMMENTS_RE = re.compile(
    r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|//[^\n]*|/\*.*?\*/',
    flags=re.S,
)


def strip_comments(code):
    return _STRIP_COMMENTS_RE.sub(lambda m: m.group(0) if m.group(0)[0] in ('"', "'") else "", code)


def used_helper_code(code, helpers, order):
    """The helper snippets the code calls, with their dependencies, in file order."""
    code_nc = strip_comments(code)
    used = set()
    pending = [n for n in order if re.search(rf"\b{n}\(", code_nc)]
    while pending:
        n = pending.pop()
        if n not in used:
            used.add(n)
            pending.extend(helpers[n][0])
    return [helpers[n][1] for n in order if n in used]


def contexts(lang_defs, only=()):
    """(Ctx, def name) for every identifier whose def exists in lang_defs, in slug order."""
    info = rs.load_metadata()
    status = rs.load_status()
    formats = rs.load_formats()
    defs = rs.load_defs()
    vectors = rs.load_vectors()
    helpers, order = rs.load_helpers()
    def_names = ts.rust_def_names()
    only = set(only)
    missing = sorted({def_names[s] for s in info} - set(lang_defs))
    if missing and not only:
        print(f"warning: no def yet for: {', '.join(missing)}", file=sys.stderr)
    out = []
    for slug in sorted(info):
        name = def_names[slug]
        crate = rs.NAME_OVERRIDES.get(slug, slug)
        if name not in lang_defs or (only and slug not in only and name not in only and crate not in only):
            continue
        row = dict(info[slug], slug=slug)
        tsv = status.get(slug, [slug, "", ""])[2]
        vec = vectors.get(tsv, []) if tsv.startswith("validate") else []
        c = rs.Ctx(slug, crate, defs[slug], row, formats.get(rs.pascal(slug)), vec, helpers, order)
        c.bad = rs.bad_characters_example(c.example)
        out.append((c, name))
    return out


def copy_license(out):
    shutil.copy(rs.TOOL_ROOT / "LICENSE.md", out / "LICENSE.md")
    lic_dst = out / "LICENSES"
    if lic_dst.exists():
        shutil.rmtree(lic_dst)
    shutil.copytree(rs.LICENSE_SRC, lic_dst)


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


_CI_WORKFLOWS = {
    "c": """      - uses: actions/checkout@v4
      - run: make test
""",
    "cpp": """      - uses: actions/checkout@v4
      - run: make test
""",
    "csharp": """      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with:
          dotnet-version: "8.0.x"
      - run: dotnet test -nologo
""",
    "elixir": """      - uses: actions/checkout@v4
      - uses: erlef/setup-beam@v1
        with:
          otp-version: "27"
          elixir-version: "1.18"
      - run: mix format --check-formatted
      - run: mix test
""",
    "go": """      - uses: actions/checkout@v4
      - uses: actions/setup-go@v5
        with:
          go-version: "1.22"
      - run: test -z "$(gofmt -l .)"
      - run: go vet ./...
      - run: go test ./...
""",
    "java": """      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
      - run: mvn -B verify
""",
    "javascript": """      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v4
        with:
          version: "10"
      - uses: actions/setup-node@v4
        with:
          node-version: "22"
      - run: pnpm test
""",
    "kotlin": """      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
      - run: mvn -B verify
""",
    "php": """      - uses: actions/checkout@v4
      - uses: shivammathur/setup-php@v2
        with:
          php-version: "8.3"
      - run: composer install --no-interaction --no-progress
      - run: composer test
""",
    "python": """      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - run: pip install pytest mypy ruff
      - run: ruff check .
      - run: ruff format --check .
      - run: mypy
      - run: pytest
""",
    "ruby": """      - uses: actions/checkout@v4
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: "3.3"
      - run: ruby -wc lib/**/*.rb
      - run: rake test
""",
    "rust": """      - uses: actions/checkout@v4
      - uses: dtolnay/rust-toolchain@stable
        with:
          components: clippy
      - run: cargo clippy --all-targets -- -D warnings
      - run: cargo test
      - env:
          RUSTDOCFLAGS: -D warnings
        run: cargo doc --no-deps
""",
    "swift": """      - uses: actions/checkout@v4
      - run: swift build --build-tests -Xswiftc -warnings-as-errors
      - run: swift test --skip-build
""",
    "typescript": """      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v4
        with:
          version: "10"
      - uses: actions/setup-node@v4
        with:
          node-version: "22"
      - run: pnpm install
      - run: pnpm run check
""",
    "zig": """      - uses: actions/checkout@v4
      - uses: mlugg/setup-zig@v2
        with:
          version: "0.17.1"
      - run: zig fmt --check .
      - run: zig build test
      - run: zig build test -Doptimize=ReleaseSafe
""",
    "specifications": """      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - run: |
          python3 -I - <<'PY'
          import json
          from pathlib import Path
          data = json.loads(Path("test-vectors.json").read_text(encoding="utf-8"))
          assert data.get("vectors"), "test-vectors.json must contain vectors"
          for name in ("README.md", "LICENSE.md"):
              assert Path(name).is_file(), f"missing {name}"
          docs = sorted(Path("spec").glob("*.md"))
          assert docs, "missing spec/*.md"
          for doc in docs:
              txt = doc.read_text(encoding="utf-8")
              assert txt.startswith("---\\n"), f"{doc}: missing front matter"
              assert "TODO" not in txt and "TBD" not in txt, f"{doc}: unfinished placeholder"
          PY
""",
}


def ci_workflow(lang, path=None):
    """GitHub Actions workflow for one package, run from the identifier repository's root: it
    triggers only on changes to the package's directory (path) and runs its steps there."""
    path = path or ("specifications" if lang == "specifications" else f"implementations/{lang}")
    runner = "macos-latest" if lang == "swift" else "ubuntu-latest"
    steps = _CI_WORKFLOWS[lang]
    watched = f'["{path}/**", ".github/workflows/{lang}.yml"]'
    return f"""name: {lang}

on:
  push:
    branches: [main]
    paths: {watched}
  pull_request:
    paths: {watched}

jobs:
  check:
    runs-on: {runner}
    defaults:
      run:
        working-directory: {path}
    steps:
{steps}"""


def identifier_root(out):
    """The identifier directory that holds the package directory out."""
    out = Path(out)
    return out.parent if out.name == "specifications" else out.parent.parent


def write_ci(out, lang):
    """Write the package's workflow to the identifier root, as .github/workflows/<lang>.yml, and
    the identifier-level files every identifier repository needs (licence, .gitignore)."""
    root = identifier_root(out)
    rel = out.relative_to(root).as_posix()
    write(root / ".github" / "workflows" / f"{lang}.yml", ci_workflow(lang, rel))
    if not (root / "LICENSE.md").is_file() or not (root / "LICENSES").is_dir():
        copy_license(root)


def compact_rows(c):
    rows, seen = [], set()
    for v, _ in [(c.example, None)] + c.examples:
        cv = rs.compact_py(c.slug, v)
        if v not in seen and v != cv and "§" not in v:
            seen.add(v)
            rows.append([rs.code_cell(v), rs.code_cell(cv)])
    if not rows:
        rows.append([rs.code_cell(c.example), rs.code_cell(c.compact_example)])
    return rows


# ---------------------------------------------------------------------------------------------
# README.md and spec/index.md. `L` is a dict of language-specific text:
#   lang, fence, title, install, requirement, quick, tutorial [(title, code)], result(r),
#   kind(k), api_rows [[item, purpose]], null_note, design [bullets], development,
#   names (dict of API names used in the spec), doc_word ("XML documentation"), source.

def readme(c, L):
    i = c.info
    tutorial = "\n".join(f"### {t}\n\n```{L['fence']}\n{body}\n```\n" for t, body in L["tutorial"])
    errs_table = rs.md_table(["Kind", "Meaning for this identifier", "Example input"], [
        [f"`{L['kind'](e)}`", rs.ERROR_GUIDE[e], rs.code_cell(c.error_example(e)) if c.error_example(e) is not None else "—"]
        for e in c.errors])
    examples_table = rs.md_table(["Input", "Result"], [[rs.code_cell(v), f"`{L['result'](r)}`"] for v, r in c.examples])
    design = "\n".join(f"- {b}" for b in L["design"])
    return f'''# {L['title']}

Validate the **{i['name_en']}** of **{i['country_en']}**{rs.native_clause(i)} in {L['lang']}.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The {L['lang']} twin of the Rust crate [`{c.crate}`]({rs.tree_url(c.crate, "implementations/rust")}): same rules, same results.

## Introduction

{i['description']}

**Where to find it:** {i['where']}

| | |
|---|---|
| Country | {rs.country_display(i)}, ISO 3166 code `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Check digit | {"yes, verified by this package" if c.has_check else "none published; format rules only"} |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

{L['install']}

{L['requirement']}

## Quick start

```{L['fence']}
{L['quick']}
```

## Tutorial

{tutorial}
## Examples

Every row below is a test in this package.

{examples_table}

## Format

{rs.md_doc(c.fmt or c.meta["doc"], L.get("advisory_fn"))}

## Validation rules

{rs.md_doc(c.meta["doc"], L.get("advisory_fn"))}

The rules run in order, and the first one broken is reported:

{errs_table}

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

{rs.md_table(["Item", "Purpose"], L["api_rows"])}

{L['null_note']}

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the {L['doc_word']} and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
{design}
- **Same as Rust.** Results match the Rust crate `{c.crate}` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. {"The check digit is verified." if c.has_check else "This scheme publishes no check-digit algorithm, so format rules are all that can be checked."}
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
{L['development']}
```

## References

- [{c.title}]({c.url})
- [Specification](spec/index.md)
- Lily Design System `{c.slug}-input` and `{c.slug}-view` components, whose documented format
  and validator this package follows.

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](LICENSE.md).
'''


def spec(c, L):
    i = c.info
    n = L["names"]
    order = "\n".join(f"{k}. `{L['kind'](e)}`: {rs.ERROR_GUIDE[e]}." for k, e in enumerate(c.errors, 1))
    kinds = rs.md_table(["Kind", "Description", "Reachable in this package"],
                        [[f"`{L['kind'](k)}`", f"`{t}`", "yes" if k in c.errors else "no"] for k, _, t in rs.ERRORS])
    contract = "\n".join(f"- {line}" for line in L["contract"])
    return f'''# Spec: {i['name_en']} ({i['country_en']}) — {L['lang']}

- **Package**: `{L['package_id']}`
- **Source**: [`{L['source']}`](../{L['source']})
- **Status**: implemented
- **Twin**: the Rust crate `{c.crate}`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `{c.slug}` components and validator; [{c.title}]({c.url})

This file is the contract for the package and the source of truth. Where the code, the
{L['doc_word']}, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | {rs.country_display(i)} |
| ISO 3166 code | `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Check digit | {"yes" if c.has_check else "none published"} |

{i['description']}

Where a person finds it: {i['where']}

## Format

{rs.md_doc(c.fmt or c.meta["doc"], L.get("advisory_fn"))}

## Normalization

### `{n['compact_sig']}`

- {c.compact_rule}
- Total over strings{n['null_clause']}.
- Idempotent: `{n['idempotent']}`.

{rs.md_table(["Input", "`compact`"], compact_rows(c))}

## Contract

### `{n['validate_sig']}`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: {rs.md_doc(c.meta["doc"], L.get("advisory_fn"))}
- The rules are tried in this order and the first broken is returned:

{order}

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- {n['valid_means']} means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  ({n['rust_map']}).

{contract}

### Error kinds

{kinds}

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

{rs.md_table(["Input", "Result"], [[rs.code_cell(v), f"`{L['result'](r)}`"] for v, r in c.examples])}

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `{L['source']}`, and the Rust twin's;
3. the {L['doc_word']} and the README;
4. the tests, including the worked examples table above.

## References

- [{c.title}]({c.url})
- Lily Design System `{c.slug}-input` and `{c.slug}-view` component documentation.
'''


def kind_doc(kind, reachable):
    """One sentence or two documenting an error kind for one identifier."""
    desc = {n: d for n, d, _ in rs.ERRORS}[kind]
    if kind in reachable:
        return f"{desc} For this identifier: {rs.ERROR_GUIDE[kind]}."
    return f"{desc} Never reported by this identifier; it exists so that every identifier package has the same error kinds."


def wrap(text, prefix, width=100):
    return rs.wrap_doc(text, prefix, width)


def json_str(s):
    """A string literal valid in C#, Java and Kotlin source: JSON escaping, non-ASCII escaped."""
    out = []
    for ch in s:
        o = ord(ch)
        if ch == '"':
            out.append('\\"')
        elif ch == "\\":
            out.append("\\\\")
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif 32 <= o < 127:
            out.append(ch)
        elif o < 0x10000:
            out.append(f"\\u{o:04x}")
        else:
            o -= 0x10000
            out.append(f"\\u{0xD800 + (o >> 10):04x}\\u{0xDC00 + (o & 0x3FF):04x}")
    return '"' + "".join(out) + '"'


def readable_str(s):
    """A string literal for documentation: JSON escaping, non-ASCII kept as is."""
    return json.dumps(s, ensure_ascii=False)


def package_dirs(lang, only=()):
    """The generated package directories for a language, for the given slugs or crates (or all)."""
    only = set(only)
    out = []
    for slug in sorted(rs.load_identifiers()):
        crate = rs.NAME_OVERRIDES.get(slug, slug)
        d = package_dir(crate, lang)
        if (not only or slug in only or crate in only) and d.exists():
            out.append(d)
    return out


if __name__ == "__main__":
    # Usage: python3 -I generator/lang_common.py LANG [slug-or-crate ...]
    # Prints the generated package directories of LANG for those identifiers (or all).
    for d in package_dirs(sys.argv[1], sys.argv[2:]):
        print(d)
