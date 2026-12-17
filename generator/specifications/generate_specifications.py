#!/usr/bin/env python3
"""Generate one language-neutral specification package per national identifier.

Each package is the implementation-ready, specification-driven contract for one identifier:
Markdown documents (requirements in RFC 2119 language, the validation algorithm in pseudocode,
test vectors, traceability, decisions) plus a machine-readable twin of the vectors,
test-vectors.json. There is no code. Names, documentation, formats, error kinds, worked examples
and compact examples come from the Rust definitions through generate.py and lang_common.py,
exactly as the language generators take them, so nothing drifts from the Rust crates. The
algorithm of each def comes from its identifier's defs/algorithm.md, written from
the Rust validator and its comments (see FORMAT.md).

Usage: python3 -I generator/specifications/generate_specifications.py [slug-or-def-name ...]
Output: <crate>/specifications/
"""

import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402
import spec_defs as sd  # noqa: E402

OUT = lc.ROOT / "specifications"
STATUS = "accepted"
ORG = "https://github.com/publicprojects-io"


def package_url(c, lang):
    """Web link to one language package in the identifier's repository."""
    return rs.tree_url(c.crate, f"implementations/{lang}")


def rust_url(c):
    """Web link to the Rust reference crate in the identifier's repository."""
    return package_url(c, "rust")
SIBLINGS = [
    ("rust", "Rust"), ("typescript", "TypeScript"), ("csharp", "C#"), ("java", "Java"), ("go", "Go"),
    ("python", "Python"), ("javascript", "JavaScript"), ("elixir", "Elixir"), ("c", "C"), ("cpp", "C++"),
    ("php", "PHP"), ("swift", "Swift"), ("kotlin", "Kotlin"), ("ruby", "Ruby"), ("zig", "Zig"),
]
DOCS = [
    ("index.md", "Index", "Entry point: summary, reading order and conformance."),
    ("identifier.md", "Identifier", "Country, ISO code, native name, description, where it is found, references."),
    ("format.md", "Format", "The written format and the normalization (compact) rule."),
    ("requirements.md", "Requirements", "Numbered, testable requirements in RFC 2119 language."),
    ("algorithm.md", "Algorithm", "The validation algorithm, step by step, in language-neutral pseudocode."),
    ("test-vectors.md", "Test vectors", "Every worked example and every compact example."),
    ("traceability.md", "Traceability", "Each requirement mapped to the vectors that test it."),
    ("glossary.md", "Glossary", "Terms used in this specification."),
    ("decisions.md", "Decisions", "Design decisions, in ADR style."),
    ("change-workflow.md", "Change workflow", "How to change this specification and its implementations together."),
]

# Pseudocode of each shared helper in generator/helpers.rs, under the same names.
HELPERS = {
    "strip_separators": ("strip_separators(value) -> string", """The value with every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` removed. Every
other character, including other whitespace and non-ASCII characters, is kept in order.""", """function strip_separators(value):
    out = ""
    for each character c of value:
        if c is not one of ' ', '.', '-', '/':
            out = out + c
    return out"""),
    "is_digits": ("is_digits(s) -> boolean", "True when `s` is non-empty and every character is an ASCII digit `0`-`9`.", """function is_digits(s):
    return len(s) > 0 and every character of s is in '0'..'9'"""),
    "is_upper": ("is_upper(s) -> boolean", "True when `s` is non-empty and every character is an ASCII upper-case letter `A`-`Z`.", """function is_upper(s):
    return len(s) > 0 and every character of s is in 'A'..'Z'"""),
    "is_upper_alnum": ("is_upper_alnum(s) -> boolean", "True when `s` is non-empty and every character is an ASCII digit or an ASCII upper-case letter.", """function is_upper_alnum(s):
    return len(s) > 0 and every character of s is in '0'..'9' or 'A'..'Z'"""),
    "check_digits": ("check_digits(s, lengths) -> success or error", """Reports `Characters` unless `is_digits(s)` (so the empty string and any non-ASCII character
report `Characters`), then `Length` unless `len(s)` is one of `lengths`. Because the character
test comes first, the length is only ever measured on an all-ASCII string.""", """function check_digits(s, lengths):
    if not is_digits(s):
        report Characters
    if len(s) is not in lengths:
        report Length
    succeed"""),
    "digits_of": ("digits_of(s) -> list of integers", """The value 0-9 of each character of an all-digit string, in order. Precisely, for each UTF-8
byte `b` of `s` the value is `(b - 48) mod 256`: meaningful for the digits `0`-`9`, and for an
ASCII letter its distance from `0` (`A` gives 17).""", """function digits_of(s):
    return [(b - 48) mod 256 for each byte b of utf8(s)]"""),
    "number": ("number(s) -> unsigned 64-bit integer", """The decimal value of an all-digit string. The computation saturates: a value above
2^64 - 1 (18446744073709551615) gives 2^64 - 1 instead of overflowing. Each byte `b` contributes
`(b - 48) mod 256`, as in `digits_of`; for an all-digit string that is its digit value.""", """function number(s):
    n = 0
    for each byte b of utf8(s):
        n = min(n * 10, 2^64 - 1)                     # saturating multiply
        n = min(n + (b - 48) mod 256, 2^64 - 1)       # saturating add
    return n"""),
    "field": ("field(s) -> unsigned 32-bit integer", """The decimal value of a short all-digit field (a day, a month, a year): `number(s)`, or
2^32 - 1 (4294967295) when that does not fit in 32 bits.""", """function field(s):
    n = number(s)
    return n if n <= 2^32 - 1 else 2^32 - 1"""),
    "weighted_sum": ("weighted_sum(digits, weights) -> integer", """The sum of `digits[i] * weights[i]` over as many positions as there are weights (or digits,
if fewer).""", """function weighted_sum(digits, weights):
    total = 0
    for i from 0 to min(len(digits), len(weights)) - 1:
        total = total + digits[i] * weights[i]
    return total"""),
    "modulo": ("modulo(digits, n) -> integer", """An all-digit string taken as a decimal number, modulo `n`, computed digit by digit so that a
long number needs no big integers.""", """function modulo(digits, n):
    r = 0
    for each byte b of utf8(digits):
        r = (r * 10 + (b - 48) mod 256) mod n
    return r"""),
    "luhn_valid": ("luhn_valid(digits) -> boolean", """True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1). False when
`digits` is not all ASCII digits or is empty.""", """function luhn_valid(digits):
    if not is_digits(digits):
        return false
    sum = 0
    for i, c in enumerate(reverse(digits)):       # i = 0 for the last (check) digit
        d = code(c) - code('0')
        if i is odd:
            d = d * 2
            if d > 9: d = d - 9
        sum = sum + d
    return sum mod 10 == 0"""),
    "verhoeff_valid": ("verhoeff_valid(digits) -> boolean", """True when `digits` (check digit last) passes the Verhoeff check, using the dihedral group
D5 multiplication table `D` and the permutation table `P`. False when `digits` is not all ASCII
digits or is empty.

`D` (row `a`, column `b`):

| a / b | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
| 1 | 1 | 2 | 3 | 4 | 0 | 6 | 7 | 8 | 9 | 5 |
| 2 | 2 | 3 | 4 | 0 | 1 | 7 | 8 | 9 | 5 | 6 |
| 3 | 3 | 4 | 0 | 1 | 2 | 8 | 9 | 5 | 6 | 7 |
| 4 | 4 | 0 | 1 | 2 | 3 | 9 | 5 | 6 | 7 | 8 |
| 5 | 5 | 9 | 8 | 7 | 6 | 0 | 4 | 3 | 2 | 1 |
| 6 | 6 | 5 | 9 | 8 | 7 | 1 | 0 | 4 | 3 | 2 |
| 7 | 7 | 6 | 5 | 9 | 8 | 2 | 1 | 0 | 4 | 3 |
| 8 | 8 | 7 | 6 | 5 | 9 | 3 | 2 | 1 | 0 | 4 |
| 9 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |

`P` (row `i mod 8`, column digit):

| i / d | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
| 1 | 1 | 5 | 7 | 6 | 2 | 8 | 3 | 0 | 9 | 4 |
| 2 | 5 | 8 | 0 | 3 | 7 | 9 | 6 | 1 | 4 | 2 |
| 3 | 8 | 9 | 1 | 6 | 0 | 4 | 3 | 5 | 2 | 7 |
| 4 | 9 | 4 | 5 | 3 | 1 | 2 | 6 | 8 | 7 | 0 |
| 5 | 4 | 2 | 8 | 6 | 5 | 7 | 3 | 9 | 0 | 1 |
| 6 | 2 | 7 | 9 | 3 | 8 | 0 | 6 | 4 | 1 | 5 |
| 7 | 7 | 0 | 4 | 6 | 9 | 1 | 3 | 2 | 5 | 8 |""", """function verhoeff_valid(digits):
    if not is_digits(digits):
        return false
    c = 0
    for i, ch in enumerate(reverse(digits)):      # i = 0 for the last (check) digit
        c = D[c][P[i mod 8][code(ch) - code('0')]]
    return c == 0"""),
    "is_calendar_date": ("is_calendar_date(year, month, day) -> boolean", """True when `year` (a full year, such as 1985), `month` (1 to 12) and `day` name a real day of
the proleptic Gregorian calendar: a year is a leap year when divisible by 4 and not by 100, or
divisible by 400. A month outside 1 to 12 is false; a day of 0 is false.""", """function is_calendar_date(year, month, day):
    leap = (year mod 4 == 0 and year mod 100 != 0) or year mod 400 == 0
    if month in {1, 3, 5, 7, 8, 10, 12}: last = 31
    else if month in {4, 6, 9, 11}: last = 30
    else if month == 2: last = 29 if leap else 28
    else: return false
    return 1 <= day <= last"""),
    "is_month_day": ("is_month_day(month, day) -> boolean", """True when the month and day could be a real day in some year: February allows 29, because the
century of a two-digit year is not always known.""", """function is_month_day(month, day):
    return is_calendar_date(2000, month, day)"""),
}


# ---------------------------------------------------------------------------------------------
# Small helpers.

def front(c, title):
    return f"---\ntitle: {json.dumps(title, ensure_ascii=False)}\nidentifier: {c.slug}\nversion: {rs.VERSION}\nstatus: {STATUS}\n---\n\n"


def cell(v):
    return rs.code_cell(v)


def name_of(c):
    return f"{c.info['name_en']} ({c.info['country_en']})"


def vectors(c):
    """[(id, input, expected, compact)] for every worked example."""
    return [(f"TV-{n}", v, r, rs.compact_py(c.slug, v)) for n, (v, r) in enumerate(c.examples, 1)]


def raw_compact_vectors(c):
    """The compact examples as raw strings, in the order of compact_rows."""
    rows, seen = [], set()
    for v, _ in [(c.example, None)] + c.examples:
        cv = rs.compact_py(c.slug, v)
        if v not in seen and v != cv and "§" not in v:
            seen.add(v)
            rows.append((v, cv))
    if not rows:
        rows.append((c.example, c.compact_example))
    return [(f"CV-{n}", v, cv) for n, (v, cv) in enumerate(rows, 1)]


def ids(items):
    return ", ".join(f"[{i}](test-vectors.md#{i.lower()})" for i in items) if items else "—"


# ---------------------------------------------------------------------------------------------
# Requirements. Stable IDs across the family: see FORMAT.md.

def requirements(c, f):
    """[(id, title, text, verification, vector ids)]."""
    tv = vectors(c)
    cv = raw_compact_vectors(c)
    all_tv = [v[0] for v in tv]
    ok_tv = [v[0] for v in tv if v[2] == "Ok"]
    bad_tv = [v[0] for v in tv if v[2] != "Ok"]
    non_ascii_tv = [v[0] for v in tv if not v[1].isascii()]
    order = ", then ".join(f"`{k}`" for k in c.errors)
    reqs = [
        ("REQ-1", "Validate", "An implementation MUST provide an operation `validate(value)` that accepts any string and returns either success (`Ok`) or exactly one error kind from [REQ-7](#req-7).", "Test", all_tv),
        ("REQ-2", "Is valid", "An implementation MUST provide an operation `is_valid(value)` that returns true exactly when `validate(value)` returns `Ok`, and false otherwise.", "Test", all_tv),
        ("REQ-3", "Compact", f"An implementation MUST provide an operation `compact(value)` that returns the normalized form of any string: {c.compact_rule[0].lower() + c.compact_rule[1:]} It MUST NOT fail for any input. See [format.md](format.md#normalization).", "Test", [v[0] for v in cv] + all_tv),
        ("REQ-4", "Compact is idempotent", "For every string `x`, `compact(compact(x))` MUST equal `compact(x)`.", "Test", [v[0] for v in cv]),
        ("REQ-5", "Validate reads the compact form", "`validate(value)` MUST apply the rules of [algorithm.md](algorithm.md) to `compact(value)`, so that `validate(x)` and `validate(compact(x))` give the same result for every string `x`.", "Test", all_tv),
        ("REQ-6", "Validated value type", f"An implementation SHOULD provide a validated value type (named `{c.ty}` or the idiomatic equivalent) that can only be made by parsing. Parsing `x` MUST fail with the error kind `validate(x)` returns, and otherwise MUST hold `compact(x)`. Its string form MUST be the compact form, and two values MUST be equal exactly when their compact forms are equal. Where the language offers both a throwing and a non-throwing parse (`parse`, `try_parse`), both SHOULD be provided.", "Test", ok_tv + bad_tv[:1]),
        ("REQ-7", "Error kinds", "An implementation MUST define exactly five error kinds, named `Characters`, `Length`, `Checksum`, `Date` and `Structure` (in the language's idiomatic casing), in that order. The short description of each kind (its message or display text) MUST be exactly the text in the table below; the long description SHOULD be as given.", "Inspection", []),
        ("REQ-8", "Errors never echo the input", "An error, message, exception or log line produced by `validate`, `is_valid`, `compact` or parsing MUST NOT contain any part of the input. The error kind and its fixed description are the whole error.", "Test, inspection", bad_tv),
        ("REQ-10", "Rule order", f"The rules MUST be tried in the order of [algorithm.md](algorithm.md), and the first rule broken MUST be the one reported. For this identifier the kinds are first reached in the order {order}.", "Test", bad_tv),
        ("REQ-11", "Same result as the reference algorithm", f"For every string `x`, `validate(x)` MUST return the same result as the algorithm in [algorithm.md](algorithm.md), and `compact(x)` the same string as its normalization rule. The Rust crate [`{c.crate}`]({rust_url(c)}) is the reference implementation of both.", "Test", all_tv),
        ("REQ-12", "Totality", "`validate`, `is_valid` and `compact` MUST return a result for every string, including the empty string, strings of any length, and strings containing non-ASCII and multi-byte characters at any position. They MUST NOT throw, panic, crash or loop for any input; a bad value is reported only as an error kind.", "Test", non_ascii_tv or bad_tv),
        ("REQ-13", "Text model", "Character tests MUST be ASCII-only: a digit is `0`-`9` and an upper-case letter is `A`-`Z`; no other Unicode digit or letter qualifies. Lengths and positions MUST be those of [algorithm.md](algorithm.md): counted in bytes of the UTF-8 encoding, which equal characters once a step has established that the value is ASCII. An implementation whose strings are UTF-16 or code points MUST give the same results as one that works on UTF-8 bytes.", "Test", non_ascii_tv or bad_tv),
        ("REQ-14", "Report, never repair", "An implementation MUST NOT trim, pad, re-case, transliterate, reorder or otherwise correct a value beyond `compact`. A value that breaks a rule MUST be reported, never repaired.", "Test", bad_tv),
        ("REQ-15", "Purity", "`validate`, `is_valid` and `compact` MUST be pure: no input or output, no global or shared mutable state, no dependence on locale, time zone, clock or environment. The same input MUST always give the same result.", "Inspection", []),
        ("REQ-16", "Privacy", "An implementation MUST NOT log, store, cache or transmit the values it validates. Its documentation SHOULD advise keeping identifiers out of logs, URLs, analytics and error messages.", "Inspection", []),
        ("REQ-17", "Standalone", "An implementation SHOULD have no runtime dependencies and SHOULD share no code with the other identifier packages of its family; it carries its own copy of every helper it uses.", "Inspection", []),
        ("REQ-18", "Valid is not issued", "Documentation MUST NOT present a successful validation as proof that the identifier was issued, is current or belongs to a person: a valid value is only well formed.", "Inspection", []),
    ]
    for n, k in enumerate(lc.KINDS):
        rid = f"REQ-{20 + n}"
        hits = [v[0] for v in tv if v[2] == k]
        if k in c.errors:
            reqs.append((rid, f"`{k}`", f"`validate` MUST report `{k}` when {rs.ERROR_GUIDE[k]}, at the step of [algorithm.md](algorithm.md) that names `{k}`, provided no earlier step has reported.", "Test", hits))
        else:
            reqs.append((rid, f"`{k}` is never reported", f"`validate` MUST NOT report `{k}` for any input: no rule of this identifier reports it. The kind still exists ([REQ-7](#req-7)), so that every package of the family has the same error kinds.", "Test", all_tv))
    reqs.append(("REQ-30", "Worked examples", "An implementation MUST give the documented result for every worked example in [test-vectors.md](test-vectors.md#worked-examples) and in `test-vectors.json`.", "Test", all_tv))
    reqs.append(("REQ-31", "Compact examples", "An implementation MUST give the documented compact form for every compact example in [test-vectors.md](test-vectors.md#compact-examples) and in `test-vectors.json`.", "Test", [v[0] for v in cv]))
    for p in f["public"]:
        reqs.append(("REQ-32", "Advisory check", f"An implementation MUST provide the advisory operation `{p}(value)` described in [algorithm.md](algorithm.md#advisory-check). It MUST NOT affect `validate`, `is_valid` or parsing: a value that fails it can still be valid.", "Test, inspection", [v[0] for v in tv if v[2] == "Ok"]))
    return reqs


# ---------------------------------------------------------------------------------------------
# Documents.

def readme(c, f):
    i = c.info
    sib = rs.md_table(["Language", "Package"], [[lab, f"[implementations/{key}]({package_url(c, key)})"] for key, lab in SIBLINGS])
    docs = rs.md_table(["Document", "Purpose"], [[f"[spec/{p}](spec/{p})", purpose] for p, _, purpose in DOCS])
    return f'''{front(c, f"{c.crate}-with-specifications")}# {c.crate}-with-specifications

The language-neutral, implementation-ready specification of the **{i['name_en']}** of
**{i['country_en']}**{rs.native_clause(i, trailing_dash=False)}.

It holds no code. It is the contract from which an implementation in any language is written,
and against which any implementation is checked: numbered requirements in RFC 2119 language, the
validation algorithm in pseudocode, and test vectors in Markdown and JSON. It follows
specification-driven development: the specification changes first, and every implementation
follows it.

## What is in it

{docs}
| [test-vectors.json](test-vectors.json) | The test vectors, machine-readable. |

Start with [spec/index.md](spec/index.md).

## The identifier at a glance

| | |
|---|---|
| Country | {rs.country_display(i)}, ISO 3166 code `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Example | {cell(c.example)} (compact form {cell(c.compact_example)}) |
| Check digit | {"yes" if c.has_check else "none published; format rules only"} |

{rs.md_doc(c.meta["doc"])}

## How to implement it

1. Read [spec/requirements.md](spec/requirements.md): it lists the operations (`validate`,
   `is_valid`, `compact`, a validated value type), the five error kinds with their exact
   descriptions, and the rules every implementation must keep.
2. Implement `compact` from [spec/format.md](spec/format.md#normalization) and `validate` from
   [spec/algorithm.md](spec/algorithm.md), step by step: each step names the error kind it
   reports, and the shared helpers are defined at the end.
3. Turn every row of [spec/test-vectors.md](spec/test-vectors.md) (or every entry of
   [test-vectors.json](test-vectors.json)) into a test.
4. Use [spec/traceability.md](spec/traceability.md) to confirm that every requirement is
   covered by a test or an inspection.

## How to check an implementation

Load [test-vectors.json](test-vectors.json). For every vector, `validate(input)` must give
`expected` (`"Ok"` or an error kind name) and `compact(input)` must give `compact`; every
compact example must give its `compact` form too. The requirements marked "Inspection" in
[spec/traceability.md](spec/traceability.md) are checked by reading the code. An implementation
that passes every vector and every inspection conforms.

## Implementations

Each sibling package implements this specification and gives the same result for every input:

{sib}

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](LICENSE.md).
'''


def index(c, f):
    i = c.info
    docs = rs.md_table(["Document", "Purpose"], [[f"[{t}]({p})", purpose] for p, t, purpose in DOCS if p != "index.md"])
    id_label = i['name_en'] if i['name'] == i['name_en'] else f"{i['name_en']} — {i['name']}"
    return f'''{front(c, f"Specification: {name_of(c)}")}# Specification: {name_of(c)}

| | |
|---|---|
| Identifier | {id_label} |
| Country | {rs.country_display(i)}, ISO 3166 code `{i['iso']}` |
| Slug | `{c.slug}` |
| Version | {rs.VERSION} |
| Status | {STATUS} |
| Reference implementation | [`{c.crate}`]({rust_url(c)}) (Rust) |

This specification is the contract for every implementation of this identifier's validator, in
every language. Where an implementation, its documentation or its tests disagree with it, this
specification wins: fix the implementation, or change the specification on purpose following
the [change workflow](change-workflow.md) and bring every implementation into line.

## Summary

{rs.md_doc(c.meta["doc"])}

An implementation provides `compact(value)`, which removes separators, and `validate(value)`,
which applies the rules to the compact form and reports the first rule broken as one of five
error kinds. Nothing is repaired. A valid value is well formed; it is not proof that the
identifier was issued.

## Documents

Read them in this order:

{docs}

The vectors are also in [test-vectors.json](../test-vectors.json).

## Conformance

An implementation conforms to this specification when:

1. it satisfies every MUST and MUST NOT in [requirements.md](requirements.md);
2. it gives the expected result and compact form for every vector in
   [test-vectors.md](test-vectors.md) and `test-vectors.json`;
3. for every other input, it gives the result of the algorithm in [algorithm.md](algorithm.md).

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be read as described in
RFC 2119 and RFC 8174 when, and only when, they appear in capitals.
'''


def identifier(c, f):
    i = c.info
    return f'''{front(c, f"Identifier: {name_of(c)}")}# Identifier: {name_of(c)}

| | |
|---|---|
| Country | {i['country_en']} |
| Country (native) | {i['country']} |
| ISO 3166 code | `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Check digit | {"yes, verified by `validate`" if c.has_check else "none published; format rules only"} |
| Error kinds reported | {", ".join(f"`{k}`" for k in c.errors)} |

## Description

{i['description']}

## Where it is found

{i['where']}

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [{c.title}]({c.url})
- Lily Design System `{c.slug}-input` and `{c.slug}-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`{c.crate}`]({rust_url(c)}).
'''


def normalization_text(c, f):
    if f["compact"]:
        return (f"{c.compact_rule}\n\nThis identifier has its own normalization; it is defined step by step in "
                f"[algorithm.md](algorithm.md#custom-normalization).")
    return (f"{c.compact_rule}\n\nPrecisely: every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` "
            f"is removed, wherever it appears; every other character, including other whitespace, letters of any "
            f"case and non-ASCII characters, is kept in order. See "
            f"[`strip_separators`](algorithm.md#strip_separators).")


def format_doc(c, f):
    rows = rs.md_table(["Example", "Input", "`compact(input)`"], [[f"[{n}](test-vectors.md#{n.lower()})", cell(v), cell(cv)] for n, v, cv in raw_compact_vectors(c)])
    return f'''{front(c, f"Format: {name_of(c)}")}# Format: {name_of(c)}

## Written format

{rs.md_doc(c.fmt or c.meta["doc"])}

## Rules in brief

{rs.md_doc(c.meta["doc"])}

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

{normalization_text(c, f)}

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

{rows}

## Example

{cell(c.example)} is valid; its compact form is {cell(c.compact_example)}.
'''


def kinds_table(c):
    return rs.md_table(["Kind", "Short description (exact)", "Long description", "Reachable here"],
                       [[f"`{k}`", f"`{t}`", d, "yes" if k in c.errors else "no"] for k, d, t in rs.ERRORS])


def requirements_doc(c, f):
    groups = {"api": [], "gen": [], "kinds": [], "spec": []}
    for rid, title, text, verif, _ in requirements(c, f):
        n = int(rid.split("-")[1])
        g = "api" if n < 10 else "gen" if n < 20 else "kinds" if n < 30 else "spec"
        part = f"### {rid}\n\n**{title}.** {text}\n\nVerification: {verif.lower()}; see [traceability](traceability.md#{rid.lower()}).\n"
        if rid == "REQ-7":
            part += "\n" + kinds_table(c) + "\n"
        groups[g].append(part)
    api, gen, kinds, spec_ = ("\n".join(groups[g]) for g in ("api", "gen", "kinds", "spec"))
    return f'''{front(c, f"Requirements: {name_of(c)}")}# Requirements: {name_of(c)}

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be read as described in RFC 2119
and RFC 8174 when, and only when, they appear in capitals. Requirement IDs are stable across the
whole family of identifier specifications: the same ID means the same requirement everywhere.
Every requirement is mapped to its tests in [traceability.md](traceability.md).

## API contract

{api}
## General rules

{gen}
## Error kinds of this identifier

The kinds are listed in their fixed order. A kind this identifier never reports is still
defined ([REQ-7](#req-7)).

{kinds}
## Identifier-specific requirements

{spec_}'''


CONVENTIONS = '''- Strings are sequences of characters (Unicode scalar values). `len(s)` is the number of
  **bytes** of the UTF-8 encoding of `s`; once a step has established that `s` is all ASCII,
  bytes and characters coincide. Where a length is measured before the ASCII check, the steps
  say so.
- Positions are 0-based. `s[i]` is the character at position `i`; `s[a..b]` is the characters
  at positions `a` to `b - 1`; `s[a..]` runs to the end.
- `report K` stops and returns the error kind `K`; `accept` stops and returns success. `x mod n`
  is the non-negative remainder. Integer arithmetic is exact unless a step says otherwise.
- `code(c)` is the code point of a character; `utf8(s)` is the sequence of bytes of the UTF-8
  encoding of `s`. Character tests are ASCII-only: a digit is `0`-`9`,
  an upper-case letter is `A`-`Z`, and no other Unicode digit or letter qualifies.
- Helpers called by name are defined in [Helpers](#helpers) at the end.'''


def algorithm_doc(c, f, name, fragment):
    helpers, order = rs.load_helpers()
    full = c.meta["code"] + ("" if f["compact"] else sd.DEFAULT_COMPACT)
    used = rs.used_helpers(full, helpers, order)
    hl = []
    for h in used:
        sig, prose, code = HELPERS[h]
        hl.append(f"### {h}\n\n`{sig}`\n\n{prose}\n\n```text\n{code}\n```\n")
    errs = "\n".join(f"{n}. `{k}`: {rs.ERROR_GUIDE[k]}." for n, k in enumerate(c.errors, 1))
    norm = ("This identifier has its own normalization, defined in [Custom normalization](#custom-normalization) below."
            if f["compact"] else
            "`compact(value) = strip_separators(value)`: every space, full stop `.`, hyphen-minus `-` and solidus `/` is removed; nothing else is touched. See [strip_separators](#strip_separators).")
    if fragment is None:
        fragment = "## Steps\n\nThe step-by-step algorithm for this def has not been written yet; until it is, the Rust crate is the only definition.\n\n## Pseudocode\n\n```text\nfunction validate_compact(s):\n    (not yet written)\n```\n"
    rust_file = sd.def_sections()[name]["file"]
    return f'''{front(c, f"Algorithm: {name_of(c)}")}# Algorithm: {name_of(c)}

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`{c.crate}`]({rust_url(c)}) (validator `{name}`), and
its comments; an implementation that follows it gives the same result as the Rust crate for every
input ([REQ-11](requirements.md#req-11)).

## Conventions

{CONVENTIONS}

## Overview

```text
function validate(value):
    return validate_compact(compact(value))

function is_valid(value):
    return validate(value) is success
```

Normalization: {norm}

Summary of the rules: {rs.md_doc(c.meta["doc"])}

The error kinds this identifier can report, in the order its rules first reach them:

{errs}

{fragment.strip()}

## Helpers

The shared helpers this algorithm uses, with the same names and meaning as in the reference
implementation.

{chr(10).join(hl)}
## Source

The reference implementation is section `{name}` of `{rust_file}` in the Rust
generator, emitted as the crate [`{c.crate}`]({rust_url(c)}).
'''


def test_vectors_doc(c, f):
    tv = rs.md_table(["ID", "Input", "Expected", "Compact form"], [[f'<a id="{i.lower()}"></a>{i}', cell(v), f"`{r}`", cell(cv)] for i, v, r, cv in vectors(c)])
    cv = rs.md_table(["ID", "Input", "`compact(input)`"], [[f'<a id="{i.lower()}"></a>{i}', cell(v), cell(x)] for i, v, x in raw_compact_vectors(c)])
    return f'''{front(c, f"Test vectors: {name_of(c)}")}# Test vectors: {name_of(c)}

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

{tv}

## Compact examples

{cv}
'''


def traceability_doc(c, f):
    rows = []
    for rid, title, _, verif, hits in requirements(c, f):
        rows.append([f'<a id="{rid.lower()}"></a>[{rid}](requirements.md#{rid.lower()})', title, verif, ids(hits)])
    gaps = [rid for rid, _, _, verif, hits in requirements(c, f) if verif == "Test" and not hits]
    gap_text = ("Every requirement verified by test has at least one vector." if not gaps else
                "Requirements verified by test with no vector here (covered by the algorithm and the reference implementation's own tests): "
                + ", ".join(gaps) + ".")
    return f'''{front(c, f"Traceability: {name_of(c)}")}# Traceability: {name_of(c)}

Each requirement of [requirements.md](requirements.md) with the way it is verified and the
vectors of [test-vectors.md](test-vectors.md) that test it. "Inspection" means the requirement
is checked by reading the implementation and its documentation.

{rs.md_table(["Requirement", "Title", "Verification", "Vectors"], rows)}

## Coverage

{gap_text}
'''


def glossary_doc(c, f):
    terms = [
        ("ASCII digit", "One of the characters `0` to `9` (U+0030 to U+0039). No other Unicode digit counts."),
        ("ASCII upper-case letter", "One of the characters `A` to `Z` (U+0041 to U+005A)."),
        ("Check digit", "A digit (or letter) computed from the other characters, so that most typing mistakes are detected." + ("" if c.has_check else " This identifier has none published.")),
        ("Compact form", "The value after normalization by `compact`: separators removed. It is what `validate` reads and what a validated value holds."),
        ("Conformance", "An implementation conforms when it meets every MUST of the requirements and passes every test vector."),
        ("Error kind", "One of `Characters`, `Length`, `Checksum`, `Date`, `Structure`: the reason a value is invalid."),
        ("Inspection", "Verification by reading the code and documentation rather than by running a test."),
        ("Length", "The number of UTF-8 bytes of a string; equal to its number of characters when it is ASCII."),
        ("Reference implementation", f"The Rust crate `{c.crate}`, which this specification is written from and checked against."),
        ("Separator", "A character removed by normalization" + (" (see the custom normalization)." if f["compact"] else ": space, full stop `.`, hyphen-minus `-`, solidus `/`.")),
        ("Test vector", "An input with its expected result and compact form (TV-n), or an input with its compact form (CV-n)."),
        ("Valid", "Accepted by `validate`: well formed. Not the same as issued, current or belonging to a person."),
        (c.info["name_en"], f"The identifier this specification is about; natively {c.info['name']}."),
        ("RFC 2119 key words", "MUST, MUST NOT, SHOULD, SHOULD NOT, MAY, with the meanings of RFC 2119 and RFC 8174 when in capitals."),
    ]
    terms.sort(key=lambda t: t[0].lower())
    return f'''{front(c, f"Glossary: {name_of(c)}")}# Glossary: {name_of(c)}

{rs.md_table(["Term", "Meaning"], [[t, m] for t, m in terms])}
'''


def decisions_doc(c, f):
    check = (f'''## ADR-3: Verify the published check digit

- **Status**: accepted
- **Context**: The scheme publishes a check-digit algorithm, which catches most single-character
  mistakes and many transpositions.
- **Decision**: `validate` verifies it and reports a mismatch as `Checksum`. Where the scheme
  defines no check digit, a package never invents one.
- **Consequences**: A mistyped value is caught at the point of entry. Values the issuer never
  hands out because their check would not fit (such as a check of 10 in a one-digit field) are
  invalid.''' if c.has_check else f'''## ADR-3: No check digit when none is published

- **Status**: accepted
- **Context**: This scheme publishes no check-digit algorithm (or publishes one that issued
  values do not always satisfy). Inventing or guessing one would reject valid values.
- **Decision**: `validate` applies the published format rules only, and never reports
  `Checksum`.
- **Consequences**: Fewer typing mistakes are caught than for a scheme with a check digit; no
  valid value is ever rejected by a guessed rule.''')
    advisory = ""
    if f["public"]:
        advisory = f'''

## ADR-6: An advisory check outside `validate`

- **Status**: accepted
- **Context**: A check digit is defined, but some genuinely issued values fail it.
- **Decision**: `validate` does not enforce it; `{f["public"][0]}` exposes it so that a caller can
  warn, not reject.
- **Consequences**: No valid value is rejected; callers who want the extra signal have it.'''
    return f'''{front(c, f"Decisions: {name_of(c)}")}# Decisions: {name_of(c)}

Design decisions, in the style of architecture decision records. They hold for every
implementation of this specification.

## ADR-1: Report, never repair

- **Status**: accepted
- **Context**: A value that breaks a rule could be "fixed" by trimming, padding, re-casing or
  guessing, but a guess can turn one person's identifier into another's.
- **Decision**: Only separators are removed (`compact`). Every other problem is reported as an
  error kind, so the person who typed the value can correct it.
- **Consequences**: Validation never changes meaning. Callers decide how to word the message;
  the kind tells them which rule failed.

## ADR-2: Standalone packages

- **Status**: accepted
- **Context**: A validator is small, and a dependency is a supply-chain and maintenance cost.
- **Decision**: Every implementation has no runtime dependencies and shares no code with the
  other identifier packages; it carries its own copy of each helper it uses.
- **Consequences**: Some helper code is duplicated across packages; each package can be audited,
  vendored and released on its own.

{check}

## ADR-4: Five fixed error kinds for the whole family

- **Status**: accepted
- **Context**: Applications often handle many identifiers and want one way to explain errors.
- **Decision**: Every package defines the same five kinds — `Characters`, `Length`, `Checksum`,
  `Date`, `Structure` — with the same fixed descriptions, even when some are unreachable.
- **Consequences**: One error-message table serves every identifier; this identifier reports
  {", ".join(f"`{k}`" for k in c.errors)}.

## ADR-5: The Rust crate is the reference, byte for byte

- **Status**: accepted
- **Context**: Languages model strings differently (UTF-8 bytes, UTF-16 units, code points), and
  edge cases such as non-ASCII input could otherwise give different answers.
- **Decision**: The algorithm is written from the Rust crate `{c.crate}`, lengths are UTF-8 byte
  counts, character tests are ASCII-only, and every implementation must give the Rust result for
  every input.
- **Consequences**: All implementations agree on every input, which the family checks by
  differential testing.{advisory}
'''


def change_workflow_doc(c, f):
    return f'''{front(c, f"Change workflow: {name_of(c)}")}# Change workflow: {name_of(c)}

This specification comes first. A change to a rule, an operation or an error condition is made
here, and every implementation follows in the same change.

## Steps

1. **Propose.** Describe the change and its reason, with a source (the issuer's documentation)
   for any rule change. Record a design decision in [decisions.md](decisions.md) if it is one.
2. **Specify.** Update [requirements.md](requirements.md), [algorithm.md](algorithm.md) and
   [format.md](format.md) as needed. A changed requirement keeps its ID; a new one gets the next
   free ID in its range; a removed one is never reused.
3. **Add vectors.** Add a vector to [test-vectors.md](test-vectors.md) and `test-vectors.json`
   for every new or changed behaviour, and update [traceability.md](traceability.md).
4. **Implement.** Change the reference implementation, the Rust crate `{c.crate}`, then every
   sibling implementation listed in the [README](../README.md#implementations).
5. **Verify.** Every implementation passes every vector, and the differential test shows that
   every implementation gives the Rust result for every generated input.
6. **Release.** Bump the version (currently {rs.VERSION}) of the specification and of every
   implementation together: a patch for clarifications, a minor version for new optional
   operations, a major version for any change of result.

## Where the sources are

These documents are generated. Edit the generator, not the generated files: the metadata and
the validator are in the identifier's `identifier.toml` and `defs/rust.rs`, and the algorithm
text is in its `defs/algorithm.md`. Regenerate with
`generator/specifications/generate_specifications.py` and check with
`generator/specifications/check.sh`.
'''


def vectors_json(c):
    return json.dumps({
        "identifier": c.slug,
        "crate": c.crate,
        "version": rs.VERSION,
        "kinds": {k: t for k, _, t in rs.ERRORS},
        "vectors": [{"id": i, "input": v, "expected": r, "compact": cv} for i, v, r, cv in vectors(c)],
        "compact_vectors": [{"id": i, "input": v, "compact": cv} for i, v, cv in raw_compact_vectors(c)],
    }, ensure_ascii=False, indent=2) + "\n"


GITIGNORE = ".DS_Store\n*.swp\n*~\n"


def main():
    sections = sd.def_sections()
    count = 0
    for c, name in lc.contexts(sections, sys.argv[1:]):
        f = sd.facts(sections[name])
        frag_path = sd.fragment_path(name)
        fragment = frag_path.read_text(encoding="utf-8") if frag_path.exists() else None
        out = lc.package_dir(c.crate, "specifications")
        spec = out / "spec"
        lc.write(out / "README.md", readme(c, f))
        lc.write(spec / "index.md", index(c, f))
        lc.write(spec / "identifier.md", identifier(c, f))
        lc.write(spec / "format.md", format_doc(c, f))
        lc.write(spec / "requirements.md", requirements_doc(c, f))
        lc.write(spec / "algorithm.md", algorithm_doc(c, f, name, fragment))
        lc.write(spec / "test-vectors.md", test_vectors_doc(c, f))
        lc.write(spec / "traceability.md", traceability_doc(c, f))
        lc.write(spec / "glossary.md", glossary_doc(c, f))
        lc.write(spec / "decisions.md", decisions_doc(c, f))
        lc.write(spec / "change-workflow.md", change_workflow_doc(c, f))
        lc.write(out / "test-vectors.json", vectors_json(c))
        lc.write(out / ".gitignore", GITIGNORE)
        lc.write_ci(out, "specifications")
        lc.copy_license(out)
        count += 1
    print(f"generated {count} specification packages")


if __name__ == "__main__":
    main()
