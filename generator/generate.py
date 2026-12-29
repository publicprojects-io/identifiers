#!/usr/bin/env python3
"""Generate one self-contained Rust crate per national identifier.

Inputs (one directory per identifier, named after its crate; see "Inputs" below):
  <crate>/identifier.toml          names, description, references, format, owner team, Lily status
                                   and worked vectors
  <crate>/defs/rust.rs             the Rust validator: a "// ==== slug" section
  defs/*.rs                        the Rust validator for each identifier, "// ==== slug" sections
  helpers.rs                       private helper snippets, copied into a crate only when used

No crate depends on another: every crate carries its own error type and its own copy of each
helper it uses.

Usage: python3 -I generator/generate.py [slug-or-def-name ...]   (from the workspace root)
Output: <crate>/implementations/rust/
"""

import json
import os
import re
import shutil
import subprocess
import sys
import tomllib
from pathlib import Path

HERE = Path(__file__).resolve().parent
TOOL_ROOT = HERE.parent
ROOT = Path(os.environ.get("IDENTIFIERS_ROOT") or TOOL_ROOT).resolve()
LICENSE_SRC = TOOL_ROOT / "LICENSES"
VERSION = "0.1.1"
# Each crate is published from its own repository, named after the crate.
# Each identifier is published from its own repository, named after its crate; every language
# package is a directory of it (implementations/<language>/).
REPOSITORY = "https://github.com/publicprojects-io/{crate}"


def tree_url(crate, path):
    """Web link to a directory of an identifier's repository."""
    return f"{REPOSITORY.format(crate=crate)}/tree/main/{path}"
RUST_VERSION = "1.101"
AUTHORS = '["Joel Parker Henderson <joel@joelparkerhenderson.com>"]'
LICENSE = "MIT OR Apache-2.0 OR BSD-3-Clause OR GPL-2.0-only OR GPL-3.0-only OR OGL-UK-3.0 OR CC-BY-SA-4.0"

# crates.io limits a crate name to 64 characters, so a few crates are not named after their slug. The
# crate name is recorded in each identifier.toml; it is filled in below, once the loaders exist.
NAME_OVERRIDES = {}

ERRORS = [
    ("Characters", "Characters that cannot appear in this identifier.", "characters that cannot appear in this identifier"),
    ("Length", "The wrong number of characters.", "the wrong number of characters"),
    ("Checksum", "The check digit or check letter does not match.", "the check digit or check letter does not match"),
    ("Date", "An embedded date of birth that is not a real calendar date.", "an embedded date that is not a real calendar date"),
    ("Structure", "Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible serial).", "a structural rule of the scheme is broken"),
]
REASON = {"characters": "Characters", "length": "Length", "checksum": "Checksum", "date": "Date", "structure": "Structure"}


def pascal(slug):
    return "".join(part.capitalize() for part in slug.split("-"))


def rust_str(s):
    return json.dumps(s, ensure_ascii=False)


def md_link(text):
    """'[Title](url)' -> (title, url)."""
    m = re.match(r"\[(.*?)\]\((.*)\)\s*$", text.strip())
    return (m.group(1), m.group(2)) if m else (text, "")


# ---------------------------------------------------------------------------------------------
# Inputs. Each identifier lives in its own directory, named after its crate, which is what its own
# repository will hold: identifier.toml (metadata, owner, worked vectors), defs/<language>.<ext>
# (the validator in each language) and defs/algorithm.md (the specification fragment). The
# generated packages go to implementations/<language>/ and specifications/ beside them.
#
# ROOT is the workspace being generated: this repository (one directory per identifier) or, with
# IDENTIFIERS_ROOT set, a single identifier's repository (identifier.toml at its root). The shared
# licence texts always come from TOOL_ROOT, this repository.

# The def file of each language, by file extension.
DEF_FILE = {
    "rs": "rust.rs", "c": "c.c", "cpp": "cpp.cpp", "cs": "csharp.cs", "ex": "elixir.ex", "go": "go.go",
    "java": "java.java", "js": "javascript.js", "kt": "kotlin.kt", "php": "php.php", "py": "python.py",
    "rb": "ruby.rb", "swift": "swift.swift", "ts": "typescript.ts", "zig": "zig.zig",
}


def identifier_dirs(root=None):
    """The directory of every identifier in the workspace, in name order."""
    root = Path(root or ROOT)
    if (root / "identifier.toml").is_file():
        return [root]
    return sorted(p.parent for p in root.glob("*/identifier.toml"))


def single_identifier(root=None):
    """True when the workspace is one identifier's own repository."""
    return (Path(root or ROOT) / "identifier.toml").is_file()


_IDENTIFIERS = None


def load_identifiers():
    """{slug: (directory, parsed identifier.toml)} for every identifier in the workspace."""
    global _IDENTIFIERS
    if _IDENTIFIERS is None:
        out = {}
        for d in identifier_dirs():
            data = tomllib.loads((d / "identifier.toml").read_text(encoding="utf-8"))
            if not single_identifier() and d.name != data["crate"]:
                sys.exit(f"{d}: directory name must be the crate name {data['crate']!r}")
            out[data["slug"]] = (d, data)
        _IDENTIFIERS = out
    return _IDENTIFIERS


def identifier_dir(crate):
    """The directory of one identifier, by crate name."""
    return ROOT if single_identifier() else ROOT / crate


def package_dir(crate, lang, root=None):
    """Directory of one generated package: implementations/<lang>/, or specifications/."""
    base = Path(root) if root else None
    base = (base if base and (base / "identifier.toml").is_file() else (base / crate if base else identifier_dir(crate)))
    if lang == "specifications":
        return base / "specifications"
    return base / "implementations" / lang


def def_files(name):
    """The def file called name (such as "rust.rs") of every identifier that has one."""
    return [d / "defs" / name for d in identifier_dirs() if (d / "defs" / name).is_file()]


def load_metadata():
    rows = {}
    for slug, (_, data) in load_identifiers().items():
        country, ident = data["country"], data["identifier"]
        rows[slug] = dict(country=country["name"], country_en=country["name_en"], iso=country["iso"],
                          name=ident["name"], name_en=ident["name_en"],
                          wiki=(ident["reference_title"], ident["reference_url"]),
                          description=ident["description"], where=ident["where_found"])
    return rows


def load_status():
    """{slug: [slug, status, detail]} from each identifier's [lily] table."""
    return {slug: [slug, data.get("lily", {}).get("status", ""), data.get("lily", {}).get("detail", "")]
            for slug, (_, data) in load_identifiers().items()}


def load_formats():
    """{PascalSlug: format line}, for identifiers that have one."""
    return {pascal(slug): data["identifier"]["format"]
            for slug, (_, data) in load_identifiers().items() if "format" in data["identifier"]}


def load_vectors():
    """{Lily validator name: [[input, "ok" | reason], ...]}, the old vectors.json shape."""
    out = {}
    for slug, (_, data) in load_identifiers().items():
        detail = data.get("lily", {}).get("detail", "")
        if detail.startswith("validate") and data.get("vectors"):
            out[detail] = [list(v) for v in data["vectors"]]
    return out


def load_defs():
    defs = {}
    for path in def_files("rust.rs"):
        for section in re.split(r"^// ==== ", path.read_text(encoding="utf-8"), flags=re.M)[1:]:
            name, body = section.split("\n", 1)
            name = name.strip()
            meta = {"name": name, "shared": [name], "compact": None, "example": None}
            lines = body.split("\n")
            i = 0
            while i < len(lines) and lines[i].startswith("// "):
                text = lines[i][3:]
                if text.startswith("SHARED by "):
                    meta["shared"] = [s.strip() for s in text[len("SHARED by "):].split(",") if s.strip()]
                    while lines[i + 1].startswith("// ") and not re.match(r"// [A-Z]+:", lines[i + 1]):
                        i += 1
                        meta["shared"] += [s.strip() for s in lines[i][3:].split(",") if s.strip()]
                elif text.startswith("COMPACT: "):
                    meta["compact"] = text[len("COMPACT: "):]
                elif text.startswith("EXAMPLE: "):
                    meta["example"] = json.loads(text[len("EXAMPLE: "):])
                i += 1
            doc = []
            while i < len(lines) and lines[i].startswith("///"):
                doc.append(lines[i][3:].strip())
                i += 1
            rest = "\n".join(lines[i:])
            code, _, tests = rest.partition("// TESTS\n")
            meta["doc"] = " ".join(doc)
            meta["code"] = code.strip() + "\n"
            meta["tests"] = tests.strip()
            if meta["example"] is None:
                sys.exit(f"{name}: no EXAMPLE")
            for slug in meta["shared"]:
                defs[slug] = meta
    return defs


NAME_OVERRIDES.update({slug: data["crate"] for slug, (_, data) in load_identifiers().items() if data["crate"] != slug})


def load_helpers():
    helpers = {}
    order = []
    text = (HERE / "helpers.rs").read_text(encoding="utf-8")
    for section in re.split(r"^// ---- ", text, flags=re.M)[1:]:
        header, body = section.split("\n", 1)
        name, _, deps = header.partition(":")
        helpers[name.strip()] = (deps.split(), body.strip() + "\n")
        order.append(name.strip())
    return helpers, order


def wrap_doc(text, prefix, width=100):
    out, line = [], prefix
    for word in text.split():
        if len(line) + len(word) + 1 > width and line.strip() != prefix.strip():
            out.append(line.rstrip())
            line = prefix
        line += ("" if line == prefix else " ") + word
    out.append(line.rstrip())
    return "\n".join(out)


def country_display(info):
    """English country name, with native name in parentheses when they differ."""
    if info["country"] == info["country_en"]:
        return info["country_en"]
    return f"{info['country_en']} ({info['country']})"


def native_clause(info, trailing_dash=True):
    """Native identifier and country clause, omitted when both match English."""
    if info["name"] == info["name_en"] and info["country"] == info["country_en"]:
        return ""
    return f" — {info['name']} ({info['country']})" + (" —" if trailing_dash else "")


def compact_doc(meta):
    note = meta["compact"]
    if note is None:
        return "The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched."
    return f"The identifier as the validator reads it: separators removed ({note}); nothing else is touched."


# ---------------------------------------------------------------------------------------------
# Analysis of a validator: what it reports, and which worked examples are known.

def strip_comments(code):
    """The code with `//` comments removed, so that prose never counts as a use of a helper."""
    return "\n".join(re.sub(r"//.*$", "", line) for line in code.split("\n"))


def used_helpers(code, helpers, order):
    code = strip_comments(code)
    used = set()
    pending = [n for n in order if re.search(rf"\b{n}\(", code)]
    while pending:
        n = pending.pop()
        if n not in used:
            used.add(n)
            pending.extend(helpers[n][0])
    return [n for n in order if n in used]


def reachable_errors(code, helpers, order):
    """The Error variants the validator can report, in the order its rules are first tried."""
    code = strip_comments(code)
    found = []
    for m in re.finditer(r"check_digits\(|E::(\w+)", code):
        names = ["Characters", "Length"] if m.group(0).startswith("check_digits") else [m.group(1)]
        for n in names:
            if n not in found:
                found.append(n)
    if "luhn_check_passes" in code and "Checksum" in found and "Err(E::Checksum)" not in code:
        found.remove("Checksum")
    return found


RUST_WHITESPACE = (
    "\t\n\x0b\x0c\r \x85\xa0\u1680\u2000\u2001\u2002\u2003\u2004\u2005\u2006\u2007\u2008\u2009\u200a"
    "\u2028\u2029\u202f\u205f\u3000"
)


def compact_py(slug, value):
    """Python mirror of each crate's `compact`, used only to write documentation examples."""
    if slug == "sverige-personnummer":
        return re.sub(r"[ .\-/+]", "", value)
    if slug in ("suomi-henkilotunnus", "italia-codice-fiscale"):
        return value.replace(" ", "")
    if slug in ("mexico-clave-unica-de-registro-de-poblacion", "zhongguo-jumin-shenfenzheng-haoma"):
        return value
    if slug == "hong-kong-identity-card":
        return re.sub(r"[ .\-/()]", "", value)
    if slug == "costa-rica-cedula-de-identidad":
        parts = value.strip(RUST_WHITESPACE).split("-")
        if len(parts) == 3 and all(p.isdigit() and p.isascii() for p in parts) and len(parts[0]) == 1 \
                and len(parts[1]) <= 4 and len(parts[2]) <= 4:
            return parts[0] + parts[1].rjust(4, "0") + parts[2].rjust(4, "0")
    return re.sub(r"[ .\-/]", "", value)


def known_examples(meta, vectors):
    """Worked examples whose results are already proven by tests: [(input, "Ok" | variant)]."""
    out = [(meta["example"], "Ok")]
    for value, reason in vectors:
        out.append((value, "Ok" if reason == "ok" else REASON[reason]))
    for m in re.finditer(r'validate\(("(?:[^"\\]|\\.)*")\),\s*(?:Ok\(\(\)\)|Err\(E::(\w+)\))', meta["tests"]):
        out.append((json.loads(m.group(1)), m.group(2) or "Ok"))
    seen, unique = set(), []
    for value, result in out:
        if value not in seen:
            seen.add(value)
            unique.append((value, result))
    return unique


def bad_characters_example(example):
    """The example with its first character replaced by "§", which every validator reports as
    `Characters`: each checks the character set before anything else that the swap could break."""
    return "§" + example[1:]


ERROR_GUIDE = {
    "Characters": "a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol",
    "Length": "too few or too many characters once separators are removed",
    "Checksum": "the check digit or check letter does not match the rest of the number, which usually means a typing mistake",
    "Date": "the embedded date of birth is not a real calendar date",
    "Structure": "a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued",
}
USER_MESSAGES = {
    "Characters": "This number contains characters that are not allowed.",
    "Length": "This number has the wrong number of characters.",
    "Checksum": "This number looks mistyped: its check digit does not match.",
    "Date": "The date of birth in this number is not a real date.",
    "Structure": "This number does not follow the issuing rules.",
}


# ---------------------------------------------------------------------------------------------
# Rendering helpers.

def esc(text):
    """Escape square brackets, so rustdoc does not read prose like [A-Z] as an intra-doc link."""
    return text.replace("[", "\\[").replace("]", "\\]")


def md_doc(text, extra_fn=None):
    """Strip Rust intra-doc link brackets (`[`name`]`) and optionally rename advisory functions."""
    out = re.sub(r"\[`([^`]+)`\]", r"`\1`", text)
    if extra_fn and extra_fn != "luhn_check_passes":
        out = out.replace("`luhn_check_passes`", f"`{extra_fn}`")
    return out


def doc_lines(markdown, prefix):
    """Markdown as doc-comment lines: prose paragraphs wrapped at 100 columns, fenced code,
    tables, lists and headings kept as they are."""
    out, in_code = [], False
    for line in markdown.split("\n"):
        if line.startswith("```"):
            in_code = not in_code
            out.append((prefix + line).rstrip())
        elif in_code or not line.strip() or line.startswith(("#", "|", "- ", "  ")):
            out.append((prefix + line).rstrip())
        else:
            out.append(wrap_doc(line, prefix))
    return "\n".join(out)


def md_table(header, rows):
    lines = ["| " + " | ".join(header) + " |", "|" + "|".join("---" for _ in header) + "|"]
    lines += ["| " + " | ".join(r) + " |" for r in rows]
    return "\n".join(lines)


def code_cell(value):
    return "`" + value.replace("|", "\\|") + "`" if value else "(empty string)"


def result_cell(result):
    return "`Ok(())`" if result == "Ok" else f"`Err(Error::{result})`"


def rust_result(result):
    return "Ok(())" if result == "Ok" else f"Err(Error::{result})"


class Ctx:
    """Everything the templates need to know about one crate."""

    def __init__(self, slug, crate, meta, info, fmt, vectors, helpers, order):
        self.slug, self.crate, self.meta, self.info, self.fmt = slug, crate, meta, info, fmt
        self.ty = pascal(crate)
        self.lib = crate.replace("-", "_")
        self.example = meta["example"]
        self.ex = rust_str(self.example)
        self.compact_example = compact_py(slug, self.example)
        code = meta["code"] + ("" if "fn compact(" in meta["code"] else "fn compact(value: &str) -> String { strip_separators(value) }")
        self.errors = reachable_errors(code, helpers, order)
        self.has_check = "Checksum" in self.errors
        self.examples = known_examples(meta, vectors)
        bad = bad_characters_example(self.example)
        if bad not in dict(self.examples):
            self.examples.append((bad, "Characters"))
        self.vectors = vectors
        self.title, self.url = info["wiki"]
        self.compact_rule = compact_doc(meta)

    def error_example(self, name):
        for value, result in self.examples:
            if result == name:
                return value
        return None


# ---------------------------------------------------------------------------------------------
# src/lib.rs

def module_doc(c):
    i = c.info
    glance = md_table(["", ""], [
        ["Country", f"{country_display(i)}, ISO 3166 code `{i['iso']}`"],
        ["Identifier", f"{i['name_en']}"],
        ["Native name", f"{i['name']}"],
        ["Check digit", "yes, verified by this crate" if c.has_check else "none published; format rules only"],
        ["Errors this crate can report", ", ".join(f"[`Error::{e}`]" for e in c.errors)],
    ])
    worked = "\n".join(f"assert_eq!(validate({rust_str(v)}), {rust_result(r)});" for v, r in c.examples)
    match_arms = "\n".join(f"    Err(Error::{e}) => println!(\"{e.lower()}: {{error_text}}\", error_text = Error::{e})," for e in c.errors)
    rules = "\n".join(f"- [`Error::{e}`]: {ERROR_GUIDE[e]}." for e in c.errors)
    native_note = f" ({esc(i['name'])})" if i["name"] != i["name_en"] else ""
    md = f"""# {i['name_en']} — {i['country_en']}

Validate the {esc(i['name_en'])} of {esc(i['country_en'])}{native_note}.

{esc(i['description'])}

**Where to find it:** {esc(i['where'])}

{glance}

## Format

{esc(c.fmt or c.meta['doc'])}

## Validation rules

{esc(c.meta['doc'])}

The rules are tried in order and the first one broken is reported:

{rules}

A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
prove that the identifier was issued, or that it belongs to the person presenting it.

## Normalization

{esc(c.compact_rule)} See [`compact`].

## Quick start

```
use {c.lib}::{{is_valid, validate, Error}};

assert_eq!(validate({c.ex}), Ok(()));
assert!(is_valid({c.ex}));
assert_eq!(validate({rust_str(bad_characters_example(c.example))}), Err(Error::Characters));
```

## Handling errors

Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.

```
use {c.lib}::{{validate, Error}};

match validate({c.ex}) {{
    Ok(()) => println!("valid"),
{match_arms}
    Err(other) => println!("invalid: {{other}}"),
}}
```

## Keeping a validated value

[`{c.ty}`] holds an identifier that has passed [`validate`], in its [`compact`] form, so code that
receives one never needs to validate it again.

```
use {c.lib}::{c.ty};

let id: {c.ty} = {c.ex}.parse()?;
assert_eq!(id.as_str(), {rust_str(c.compact_example)});
# Ok::<(), {c.lib}::Error>(())
```

## Worked examples

```
use {c.lib}::{{validate, Error}};

{worked}
```

## Privacy

A national identifier is personal data. Validate it where it is entered, store it only where
it is needed, and keep it out of logs, URLs and error messages. This crate never logs, stores or
transmits anything; [`Error`] values carry no part of the input.

## Specification

The contract this crate implements, with every rule and worked example, is in `spec/index.md`
in the crate's source. The spec is the source of truth: a change to a rule changes the spec,
the code, this documentation and the tests together.

## References

- [{c.title}]({c.url})
- Lily Design System `{c.slug}-input` and `{c.slug}-view` components, whose documented format
  and validator this crate follows.
"""
    return doc_lines(md, "//! ")


def error_enum(c):
    variants = []
    for name, doc, _ in ERRORS:
        reach = (f"This crate reports it for {ERROR_GUIDE[name]}." if name in c.errors
                 else "This identifier's rules never report this variant; it exists so that every identifier crate has the same error type.")
        ex = c.error_example(name)
        example = ""
        if ex is not None:
            example = f"\n///\n/// ```\n/// assert_eq!({c.lib}::validate({rust_str(ex)}), Err({c.lib}::Error::{name}));\n/// ```"
        variants.append(f"    {wrap_doc(doc + ' ' + reach, '    /// ').strip()}{example.replace(chr(10) + '///', chr(10) + '    ///')}\n    {name},")
    displays = "\n".join(f"            Self::{name} => {rust_str(text)}," for name, _, text in ERRORS)
    body = "\n\n".join(variants)
    return f'''/// Why an identifier failed validation: which rule it broke.
///
/// [`validate`] reports the first rule broken. The variants are the same in every identifier
/// crate of this family, so code that handles several identifiers can treat their errors alike.
/// An `Error` carries no part of the rejected input, so it is safe to log.
///
/// # Examples
///
/// ```
/// use {c.lib}::{{validate, Error}};
///
/// let error = validate({rust_str(bad_characters_example(c.example))}).unwrap_err();
/// assert_eq!(error, Error::Characters);
/// assert_eq!(error.to_string(), "characters that cannot appear in this identifier");
/// ```
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum Error {{
{body}
}}

/// Writes a short lower-case description of the rule that failed, suitable for a log line or
/// as the basis of a user-facing message.
impl fmt::Display for Error {{
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {{
        f.write_str(match self {{
{displays}
        }})
    }}
}}

/// `Error` is a standard error, so it works with `?`, `Box<dyn std::error::Error>` and error
/// reporting crates.
impl std::error::Error for Error {{}}

/// Short alias used by the validator below, so that each rule reads `Err(E::Checksum)`.
type E = Error;
'''


def api_items(c):
    errs = "\n".join(f"/// - [`Error::{e}`]: {ERROR_GUIDE[e]}." for e in c.errors)
    validate_doc = wrap_doc(f"Validates a {c.info['name_en']} ({c.info['country_en']}).", "/// ")
    rules = wrap_doc(esc(c.meta["doc"]), "/// ")
    return f'''{validate_doc}
///
{rules}
///
/// The value is first reduced to its [`compact`] form; the rules then run in order and the
/// first one broken is returned.
///
/// # Arguments
///
/// * `value` — the identifier as typed or stored, with or without separators.
///
/// # Returns
///
/// `Ok(())` when every rule passes. A passing value is well formed; it is not proof that the
/// identifier was issued.
///
/// # Errors
///
{errs}
///
/// # Examples
///
/// ```
/// use {c.lib}::{{validate, Error}};
///
/// assert_eq!(validate({c.ex}), Ok(()));
/// assert_eq!(validate({rust_str(bad_characters_example(c.example))}), Err(Error::Characters));
/// ```
pub fn validate(value: &str) -> Result<(), Error> {{
    // Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(&compact(value))
}}

/// True when [`validate`] accepts the identifier.
///
/// Use it where only a yes or no is needed, such as filtering a list; use [`validate`] when the
/// reason for a rejection matters.
///
/// # Examples
///
/// ```
/// use {c.lib}::is_valid;
///
/// assert!(is_valid({c.ex}));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {{
    validate(value).is_ok()
}}

/// A {c.info['name_en']} ({c.info['country_en']}) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`{c.ty}::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `{c.ty}` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use {c.lib}::{c.ty};
///
/// let id: {c.ty} = {c.ex}.parse()?;
/// assert_eq!(id.as_str(), {rust_str(c.compact_example)});
/// assert_eq!(id.to_string(), {rust_str(c.compact_example)});
/// # Ok::<(), {c.lib}::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct {c.ty}(String);

impl {c.ty} {{
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use {c.lib}::{{{c.ty}, Error}};
    ///
    /// assert!({c.ty}::parse({c.ex}).is_ok());
    /// assert_eq!({c.ty}::parse({rust_str(bad_characters_example(c.example))}), Err(Error::Characters));
    /// ```
    pub fn parse(value: &str) -> Result<Self, Error> {{
        let normalized = compact(value);
        validate_compact(&normalized)?;
        Ok(Self(normalized))
    }}

    /// The identifier in its [`compact`] form.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = {c.lib}::{c.ty}::parse({c.ex}).unwrap();
    /// assert_eq!(id.as_str(), {rust_str(c.compact_example)});
    /// ```
    #[must_use]
    pub fn as_str(&self) -> &str {{
        &self.0
    }}

    /// The identifier in its [`compact`] form, as an owned string.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = {c.lib}::{c.ty}::parse({c.ex}).unwrap();
    /// assert_eq!(id.into_string(), {rust_str(c.compact_example)});
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {{
        self.0
    }}
}}

/// Parses with [`{c.ty}::parse`], so `"...".parse::<{c.ty}>()` validates.
impl FromStr for {c.ty} {{
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {{
        Self::parse(value)
    }}
}}

/// Converts with [`{c.ty}::parse`], so `{c.ty}::try_from("...")` validates.
impl TryFrom<&str> for {c.ty} {{
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {{
        Self::parse(value)
    }}
}}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for {c.ty} {{
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {{
        f.write_str(&self.0)
    }}
}}

/// Borrows the [`compact`] form.
impl AsRef<str> for {c.ty} {{
    fn as_ref(&self) -> &str {{
        &self.0
    }}
}}
'''


def compact_fn_doc(c):
    return f'''{wrap_doc(esc(c.compact_rule), "/// ")}
///
/// [`validate`] calls this first, and [`{c.ty}`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!({c.lib}::compact({c.ex}), {rust_str(c.compact_example)});
/// ```
#[must_use]
pub fn compact('''


def lib_rs(c, helpers, order):
    code = c.meta["code"]
    if "fn compact(" in code:
        code = code.replace("fn compact(", compact_fn_doc(c), 1)
        compact_fn = ""
    else:
        compact_fn = compact_fn_doc(c) + "value: &str) -> String {\n    strip_separators(value)\n}\n"
    validator = ("// ---------------------------------------------------------------------------------------------\n"
                 "// The validator. It receives the compact form and applies the scheme's rules in order,\n"
                 "// returning the first rule broken. Every slice it takes is preceded by a character or\n"
                 "// length check, so slicing never splits a multi-byte character and never panics.\n\n"
                 + code)
    all_code = code + compact_fn
    helper_code = "\n".join(helpers[n][1] for n in used_helpers(all_code, helpers, order))
    if helper_code:
        helper_code = ("// ---------------------------------------------------------------------------------------------\n"
                       "// Private helpers. Each identifier crate carries its own copy of the helpers it uses, so the\n"
                       "// crates share no code and have no dependencies.\n\n" + helper_code)

    tests = [f"        assert_eq!(validate({rust_str(v)}), {rust_result(r).replace('Error::', 'E::')});" for v, r in c.examples]
    extra = "\n".join("    " + line if line else "" for line in c.meta["tests"].split("\n")) if c.meta["tests"] else ""
    return f'''{module_doc(c)}
#![forbid(unsafe_code)]
#![deny(missing_docs)]
#![deny(clippy::pedantic)]

use core::fmt;
use core::str::FromStr;

{error_enum(c)}
{api_items(c)}
{compact_fn}
{validator}
{helper_code}
/// The README's code examples, compiled and run as doctests so that the README cannot drift
/// from the code.
#[cfg(doctest)]
#[doc = include_str!("../README.md")]
pub struct ReadmeDoctests;

#[cfg(test)]
mod tests {{
    use super::*;

    /// The documented example is valid, and every constructor agrees with `validate`.
    #[test]
    fn example_is_valid() {{
        assert_eq!(validate({c.ex}), Ok(()));
        assert!(is_valid({c.ex}));
        let id = {c.ty}::parse({c.ex}).unwrap();
        assert_eq!(id.as_str(), compact({c.ex}));
        assert_eq!(id.as_str(), {rust_str(c.compact_example)});
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!({c.ty}::try_from({c.ex}), Ok(id.clone()));
        assert_eq!({c.ex}.parse::<{c.ty}>(), Ok(id.clone()));
        assert_eq!(id.into_string(), compact({c.ex}));
    }}

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {{
{chr(10).join(tests)}
    }}

    /// Invariant: `compact` is idempotent, and validating a value or its compact form agrees.
    #[test]
    fn compact_is_idempotent() {{
        for (value, _) in WORKED {{
            let once = compact(value);
            assert_eq!(compact(&once), once);
            assert_eq!(validate(value), validate(&once));
        }}
    }}

    /// Invariant: validation is total. No input panics, including multi-byte characters at
    /// every position and strings of every length up to well past the identifier's.
    #[test]
    fn never_panics() {{
        let example: Vec<char> = {c.ex}.chars().collect();
        for i in 0..example.len() {{
            for replacement in ['é', '€', '𝟘', '\\u{{0}}', 'a', 'Z', '-', ' '] {{
                let mut chars = example.clone();
                chars[i] = replacement;
                let value: String = chars.iter().collect();
                let _ = validate(&value);
                let _ = compact(&value);
            }}
        }}
        // A two-byte character in place of two one-byte characters keeps the byte length the
        // same, which catches a validator that checks the length in bytes and then slices.
        for i in 0..example.len().saturating_sub(1) {{
            for replacement in ['é', 'ß', 'Ñ'] {{
                let mut chars = example.clone();
                chars[i] = replacement;
                chars.remove(i + 1);
                let _ = validate(&chars.iter().collect::<String>());
            }}
        }}
        for n in 0..40 {{
            for c in ['0', '9', 'A', 'é', '€', '§'] {{
                let _ = validate(&c.to_string().repeat(n));
            }}
        }}
    }}

    /// Invariant: an `Error` displays as a fixed description and never echoes the input.
    #[test]
    fn errors_do_not_echo_input() {{
        let error = validate({rust_str(bad_characters_example(c.example))}).unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(E::Checksum.to_string(), "the check digit or check letter does not match");
    }}

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
{chr(10).join(f"        ({rust_str(v)}, {rust_result(r)})," for v, r in c.examples)}
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {{
        for (value, expected) in WORKED {{
            assert_eq!(validate(value), *expected, "{{value}}");
        }}
    }}

{extra}
}}
'''


# ---------------------------------------------------------------------------------------------
# README.md

def readme(c):
    i = c.info
    errs_table = md_table(["Variant", "Meaning for this identifier", "Example input"], [
        [f"`Error::{e}`", ERROR_GUIDE[e], code_cell(c.error_example(e)) if c.error_example(e) is not None else "—"]
        for e in c.errors])
    examples_table = md_table(["Input", "Result"], [[code_cell(v), result_cell(r)] for v, r in c.examples])
    msg_arms = "\n".join(f'        Error::{e} => "{USER_MESSAGES[e]}",' for e in [n for n, _, _ in ERRORS])
    worked = "\n".join(f"assert_eq!(validate({rust_str(v)}), {rust_result(r)});" for v, r in c.examples)
    bad = rust_str(bad_characters_example(c.example))
    return f'''# {c.crate}

Validate the **{i['name_en']}** of **{i['country_en']}**{native_clause(i)} in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

{i['description']}

**Where to find it:** {i['where']}

| | |
|---|---|
| Country | {country_display(i)}, ISO 3166 code `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Check digit | {"yes, verified by this crate" if c.has_check else "none published; format rules only"} |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
{c.crate} = "{VERSION}"
```

The minimum supported Rust version is {RUST_VERSION}.

## Quick start

```rust
use {c.lib}::{{is_valid, validate, Error}};

// A well-formed value passes.
assert_eq!(validate({c.ex}), Ok(()));
assert!(is_valid({c.ex}));

// A malformed value fails with the rule it broke.
assert_eq!(validate({bad}), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: {c.compact_rule[0].lower() + c.compact_rule[1:]}

```rust
use {c.lib}::validate;

let typed = {c.ex};
if validate(typed).is_ok() {{
    // Accept the value.
}}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use {c.lib}::{{validate, Error}};

fn message(error: Error) -> &'static str {{
    match error {{
{msg_arms}
    }}
}}

let error = validate({bad}).unwrap_err();
assert_eq!(message(error), "{USER_MESSAGES["Characters"]}");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`{c.ty}` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use {c.lib}::{c.ty};

fn record(id: &{c.ty}) -> String {{
    format!("stored {{}} characters", id.as_str().len())
}}

let id: {c.ty} = {c.ex}.parse().unwrap();
assert_eq!(id.as_str(), {rust_str(c.compact_example)});
println!("{{}}", record(&id));
```

`{c.ty}` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: {c.compact_rule[0].lower() + c.compact_rule[1:]}

```rust
use {c.lib}::compact;

assert_eq!(compact({c.ex}), {rust_str(c.compact_example)});
```

### 5. Check many values at once

```rust
use {c.lib}::{{is_valid, validate}};

let inputs = [{c.ex}, {bad}, ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, [{c.ex}]);

let problems: Vec<String> = inputs
    .into_iter()
    .filter_map(|value| validate(value).err())
    .map(|error| error.to_string())
    .collect();
assert_eq!(problems.len(), 2);
```

## Examples

Every row below is a test in this crate.

{examples_table}

```rust
use {c.lib}::{{validate, Error}};

{worked}
```

## Format

{md_doc(c.fmt or c.meta["doc"])}

## Validation rules

{md_doc(c.meta["doc"])}

The rules run in order, and the first one broken is reported:

{errs_table}

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `{c.ty}` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
| `Error` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `Display` and `std::error::Error`. |
{("| `luhn_check_passes(&str) -> bool` | Advisory Luhn check; a failure does not make the value invalid. |" + chr(10)) if "pub fn luhn_check_passes" in c.meta["code"] else ""}
Full documentation is in the rustdoc: `cargo doc --open`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the rustdoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** `validate` returns for every `&str`, including empty strings and any Unicode; it
  never panics. A test feeds it multi-byte characters at every position.
- **Standalone.** The crate has no dependencies and shares no code with the other identifier
  crates in its family: it carries its own copy of every helper it uses.
- **Strict lints.** `unsafe` is forbidden; missing documentation and every Clippy pedantic lint
  are errors.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This crate never logs, stores or transmits anything, and its errors carry no part of
the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. {"The check digit is verified." if c.has_check else "This scheme publishes no check-digit algorithm, so format rules are all that can be checked."}
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
cargo test                        # unit tests, doctests and the README examples
cargo clippy --all-targets        # pedantic lints are denied
cargo doc --no-deps --open
```

## References

- [{c.title}]({c.url})
- [Specification](spec/index.md)
- Lily Design System `{c.slug}-input` and `{c.slug}-view` components, whose documented format
  and validator this crate follows.

## License

{LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](LICENSE.md).
'''


# ---------------------------------------------------------------------------------------------
# spec/index.md

def spec(c):
    i = c.info
    order = "\n".join(f"{n}. `{e}`: {ERROR_GUIDE[e]}." for n, e in enumerate(c.errors, 1))
    compact_rows = []
    seen = set()
    for v, _ in [(c.example, None)] + c.examples:
        cv = compact_py(c.slug, v)
        if v not in seen and v != cv and "§" not in v:
            seen.add(v)
            compact_rows.append([code_cell(v), code_cell(cv)])
    if not compact_rows:
        compact_rows.append([code_cell(c.example), code_cell(c.compact_example)])
    variants = md_table(["Variant", "Display text", "Reachable in this crate"],
                        [[f"`{n}`", f"`{t}`", "yes" if n in c.errors else "no"] for n, _, t in ERRORS])
    return f'''# Spec: {i['name_en']} ({i['country_en']})

- **Crate**: `{c.crate}`
- **Module**: [`src/lib.rs`](../src/lib.rs)
- **Status**: implemented
- **Rules source**: Lily Design System `{c.slug}` components and validator; [{c.title}]({c.url})

This file is the contract for the crate and the source of truth. Where the code, the rustdoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others into line in the same change.

## Identifier

| | |
|---|---|
| Country | {country_display(i)} |
| ISO 3166 code | `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Check digit | {"yes" if c.has_check else "none published"} |

{i['description']}

Where a person finds it: {i['where']}

## Format

{md_doc(c.fmt or c.meta["doc"])}

## Normalization

### `compact(value: &str) -> String`

- {c.compact_rule}
- Total: returns for every input and never panics.
- Idempotent: `compact(&compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
{chr(10).join("| " + " | ".join(r) + " |" for r in compact_rows)}

## Contract

### `validate(value: &str) -> Result<(), Error>`

- Validates `compact(value)`; therefore `validate(x) == validate(&compact(x))`.
- Rules: {md_doc(c.meta["doc"])}
- The rules are tried in this order and the first broken is returned:

{order}

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Ok(())` means well formed, not issued.

### `is_valid(value: &str) -> bool`

- `is_valid(x) == validate(x).is_ok()`.

### `{c.ty}`

- `{c.ty}::parse(x)` is `Err(e)` iff `validate(x) == Err(e)`, and otherwise holds `compact(x)`.
- `FromStr` and `TryFrom<&str>` behave exactly as `parse`.
- `as_str`, `into_string`, `Display` and `AsRef<str>` give the compact form.
- `Eq`, `Ord` and `Hash` compare the compact form.

### `Error`

{variants}

An `Error` carries no part of the input.

## Worked examples

Each row is asserted by the crate's tests.

{md_table(["Input", "`validate`"], [[code_cell(v), result_cell(r)] for v, r in c.examples])}

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no input panics, including empty strings, multi-byte characters at any position and
  strings of any length.
- No `unsafe`, no dependencies, no code shared with other crates.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file;
2. the code in `src/lib.rs`;
3. the rustdoc and the README;
4. the tests, including the worked examples table above.

## References

- [{c.title}]({c.url})
- Lily Design System `{c.slug}-input` and `{c.slug}-view` component documentation.
'''


def cargo_toml(crate, info):
    description = f"Validate the {info['name_en']} of {info['country_en']}: format, embedded date and check digit where published."
    iso = re.sub(r"[^a-z0-9-]", "", info["iso"].lower())[:20]
    return f'''[package]
name = "{crate}"
version = "{VERSION}"
edition = "2024"
rust-version = "{RUST_VERSION}"
authors = {AUTHORS}
description = {rust_str(description)}
readme = "README.md"
repository = "{REPOSITORY.format(crate=crate)}"
license = "{LICENSE}"
keywords = ["national-identifier", "identity", "validation", "checksum", "{iso}"]
categories = ["parser-implementations"]
include = ["src/**/*", "spec/**/*", "clippy.toml", "LICENSE.md", "LICENSES/**/*", "README.md"]

[dependencies]

[lints.rust]
missing_docs = "deny"
unsafe_code = "forbid"

[lints.clippy]
pedantic = {{ level = "deny", priority = -1 }}
'''


# Proper names of documents, agencies and portals that appear in prose. They are not code, so
# they are declared valid for clippy::doc_markdown instead of being put in backticks. ".." keeps
# clippy's default list.
CLIPPY_TOML = """doc-valid-idents = ["DigiD", "JShShIR", "MijnOverheid", "MyKad", "PhilHealth", "PhilID", "PhilSys", "ePhilID", ".."]
"""


def main():
    info = load_metadata()
    status = load_status()
    formats = load_formats()
    defs = load_defs()
    vectors = load_vectors()
    helpers, order = load_helpers()
    missing = sorted(set(info) - set(defs))
    extra = sorted(set(defs) - set(info))
    if missing or extra:
        sys.exit(f"missing defs: {missing}\nunknown defs: {extra}")
    only = set(sys.argv[1:])
    generated = []
    for slug in sorted(info):
        crate = NAME_OVERRIDES.get(slug, slug)
        if only and slug not in only and crate not in only and defs[slug]["name"] not in only:
            continue
        row = dict(info[slug], slug=slug)
        ts = status.get(slug, [slug, "", ""])[2]
        vec = vectors.get(ts, []) if ts.startswith("validate") else []
        c = Ctx(slug, crate, defs[slug], row, formats.get(pascal(slug)), vec, helpers, order)
        out = package_dir(crate, "rust")
        (out / "src").mkdir(parents=True, exist_ok=True)
        (out / "spec").mkdir(parents=True, exist_ok=True)
        (out / "Cargo.toml").write_text(cargo_toml(crate, row), encoding="utf-8")
        (out / "README.md").write_text(readme(c), encoding="utf-8")
        (out / "spec" / "index.md").write_text(spec(c), encoding="utf-8")
        lib_path = out / "src" / "lib.rs"
        lib_path.write_text(lib_rs(c, helpers, order), encoding="utf-8")
        (out / "clippy.toml").write_text(CLIPPY_TOML, encoding="utf-8")
        (out / ".gitignore").write_text("/target\n/Cargo.lock\n", encoding="utf-8")
        if str(HERE) not in sys.path:
            sys.path.insert(0, str(HERE))
        import lang_common as lc
        lc.write_ci(out, "rust")
        lc.copy_license(out)
        generated.append(str(lib_path))
    if generated and shutil.which("rustfmt"):
        subprocess.run(["rustfmt", "--edition", "2024", *generated], cwd=ROOT, check=True)
    print(f"generated {len(generated)} crates")


if __name__ == "__main__":
    main()
