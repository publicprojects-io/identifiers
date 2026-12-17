# Specification packages: layout and algorithm files

`generate_specifications.py` writes one language-neutral, implementation-ready specification per
national identifier, at `<crate>/specifications/`. There is no code in a
package: it is the contract from which an implementation in any language is written and checked.
Every document is generated, so it can be regenerated: names, descriptions, formats, error
kinds, worked examples and compact examples come from the Rust metadata through `generate.py`
and `lang_common.py` (exactly as the C#, Java and Go generators take them), and the validation
algorithm comes from the hand-written fragment `<crate>/defs/algorithm.md`, written from the
Rust validator in `<crate>/defs/rust.rs` and its comments.

## Package layout

```text
<crate>/specifications/
├── README.md              what the package is, how to implement or check against it, sibling implementations
├── LICENSE.md, LICENSES/  the family's licences (lang_common.copy_license)
├── .gitignore
├── test-vectors.json      machine-readable twin of spec/test-vectors.md
└── spec/
    ├── index.md           entry point: summary, reading order, conformance
    ├── identifier.md      country, ISO code, native name, description, where found, references
    ├── format.md          format, alphabet, length, normalization (compact) rule and examples
    ├── requirements.md    numbered RFC 2119 requirements REQ-1 ... with stable IDs
    ├── algorithm.md       the validation algorithm in pseudocode, with helper definitions
    ├── test-vectors.md    every worked example (TV-n) and every compact example (CV-n)
    ├── traceability.md    each requirement mapped to the vectors that test it
    ├── glossary.md        terms used in the spec
    ├── decisions.md       design decisions, ADR style
    └── change-workflow.md how to change the spec and its implementations together
```

Every Markdown document under `spec/` starts with YAML front matter:

```yaml
---
title: <document title>
identifier: <slug>
version: <rs.VERSION>
status: accepted
---
```

### Requirement IDs

IDs are stable across the whole family, so `REQ-21` means the same thing in every package:
REQ-1 to REQ-9 cover the API contract, REQ-10 to REQ-19 the general rules (rule order, totality,
purity, privacy, no repair, text model), REQ-20 to REQ-24 the five error kinds in the fixed
order Characters, Length, Checksum, Date, Structure (an unreachable kind is a MUST NOT), and
REQ-30 onwards identifier-specific requirements (worked examples, an advisory check).

### test-vectors.json

```json
{
  "identifier": "<slug>",
  "crate": "<crate>",
  "version": "0.1.0",
  "kinds": {"Characters": "<fixed description>", "...": "..."},
  "vectors": [
    {"id": "TV-1", "input": "943 476 5919", "expected": "Ok", "compact": "9434765919"}
  ]
}
```

`expected` is `"Ok"` or one of the five kind names; `compact` is `compact(input)`. `check.sh`
verifies every vector against the Rust crate.

## Algorithm files: `<crate>/defs/algorithm.md`

One file per identifier, for the `// ==== <slug>` section of its `defs/rust.rs` (115 files). The file is a
Markdown fragment (no front matter, no H1) that the generator pastes into `spec/algorithm.md`
of every package that uses the def. Before it the generator writes the front matter, the title,
the conventions below, and the normalization rule; after it, the definitions of every shared
helper the def uses (from `generator/helpers.rs`), so the fragment may call them by name.

The Rust code and its comments are the source of truth. Read the whole section: the `///` doc
line, every comment, the code, any `fn compact`, any `pub fn`, and the tests. The fragment must
describe **exactly** what the code does, including odd corners (saturation, byte positions,
which check wins when two could fire), not what the scheme's documentation says it should do.

### Required shape

```markdown
## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 10, else report `Length`.
   `check_digits(s, [10])`.
2. **Check digit.** ... else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                      # Characters, Length
    d = digits_of(s)
    remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) mod 11
    check = 0 if remainder == 0 else 11 - remainder
    if check == 10 or check != d[9]:
        report Checksum
    accept
```

## Notes

- Non-ASCII input: ...
```

Sections, in this order:

- `## Steps` (required): a numbered list. Each step has a short bold name, says in prose what
  it checks, and names the error it reports in backticks with the words "report `Kind`" (or
  says it reports nothing). The last step is "Accept." Every error kind the Rust validator can
  report must appear, and the order of steps is the order in the code.
- `## Pseudocode` (required): one ```` ```text ```` block, `function validate_compact(s):`,
  a faithful line-by-line rendering of the Rust function, with `# Kind` comments on lines that
  can report.
- `## Custom normalization` (required when the section defines `fn compact`): the steps and
  pseudocode of `compact(value)`, which then replaces the default rule (strip space, dot, dash,
  slash).
- `## Advisory check` (required when the section defines a `pub fn`, such as
  `luhn_check_passes`): its contract and pseudocode; say plainly that it never affects
  `validate`.
- `## Notes` (optional but recommended): non-ASCII and edge-case behaviour that follows from the
  code (for example "a non-ASCII character fails step 1, so it is always reported as
  `Characters`", or the exceptions when a length is checked before the characters), tables the
  algorithm uses (letter values, weights, region codes), and anything surprising.

Headings inside the fragment are `##` (sections) and `###` (sub-sections) only. Do not write a
`#` heading, YAML front matter, links other than to `format.md#normalization` or to
`#helpers` / `#<helper-name>` anchors in the same document, or the word TODO.

### Pseudocode conventions (also printed in every `spec/algorithm.md`)

- Strings are sequences of characters (Unicode scalar values). `len(s)` is the number of
  **bytes** of the UTF-8 encoding of `s`, as in Rust; once a step has established that `s` is
  all ASCII, bytes and characters coincide. A step that measures length before the ASCII check
  must say so, and say what a multi-byte character does to the count.
- Positions are 0-based. `s[i]` is the character at position `i`; `s[a..b]` is the characters at
  positions `a` to `b - 1` (half-open); `s[a..]` runs to the end.
- `report K` stops and returns the error kind `K`; `accept` stops and returns success. `x mod n`
  is the non-negative remainder. Integer arithmetic is exact unless a step says otherwise
  (`number` saturates at 2^64 - 1; `field` saturates at 2^32 - 1).
- `code(c)` is the code point of a character; `utf8(s)` is the byte sequence of the UTF-8
  encoding of `s`. `digits_of` and `number` work per byte, with value `(b - 48) mod 256`.
- Letters are ASCII letters; "upper-case" means `A` to `Z` only. Character tests are ASCII-only:
  a non-ASCII letter or digit is never a letter or digit.
- Shared helpers keep their Rust names (`strip_separators`, `is_digits`, `is_upper`,
  `is_upper_alnum`, `check_digits`, `digits_of`, `number`, `field`, `weighted_sum`, `modulo`,
  `luhn_valid`, `verhoeff_valid`, `is_calendar_date`, `is_month_day`) and are defined in the
  generated `## Helpers` section. A private helper of the def itself (such as `baltic_check`)
  is defined in the fragment, under `### <name>` inside `## Steps` or `## Notes`.
  `check_digits(s, lengths)` reports `Characters` unless `is_digits(s)`, then `Length` unless
  `len(s)` is one of `lengths`.

### What the checker enforces

`check.sh` (through `check_specifications.py`) fails a package whose algorithm fragment:
lacks `## Steps` or `## Pseudocode`; does not mention, in backticks, every error kind the Rust
validator can report; does not mention every shared helper and every private function the Rust
section calls; lacks `## Custom normalization` when the section has `fn compact`, or
`## Advisory check` when it has a `pub fn`; or contains TODO. Run
`python3 -I generator/specifications/check_specifications.py --algorithms [slug ...]` to lint
fragments alone.

## Generator conventions

- `generate_specifications.py [slug-or-crate ...]` regenerates all or some packages;
  `rm -rf */specifications && python3 -I generator/specifications/generate_specifications.py`
  prints `generated 115 specification packages`.
- A def without an algorithm file still generates, with a visible gap the checker reports.
- `check.sh` (every identifier, or the `<crate>/specifications` directories given) validates the Markdown (front matter, internal links and anchors,
  tables, no TODO), lints the algorithm fragments, checks `test-vectors.json` against
  `spec/test-vectors.md`, verifies every vector against the Rust crates with a throwaway runner
  in `target/spec-check` (built with `difftest_langs.run_rust`), and prints
  `packages failing: X of N`.
