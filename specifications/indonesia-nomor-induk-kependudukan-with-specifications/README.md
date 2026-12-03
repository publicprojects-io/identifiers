---
title: "indonesia-nomor-induk-kependudukan-with-specifications"
identifier: indonesia-nomor-induk-kependudukan
version: 0.1.0
status: accepted
---

# indonesia-nomor-induk-kependudukan-with-specifications

The language-neutral, implementation-ready specification of the **Population Identification Number (NIK)** of
**Indonesia** — Nomor Induk Kependudukan (NIK) (Indonesia).

It holds no code. It is the contract from which an implementation in any language is written,
and against which any implementation is checked: numbered requirements in RFC 2119 language, the
validation algorithm in pseudocode, and test vectors in Markdown and JSON. It follows
specification-driven development: the specification changes first, and every implementation
follows it.

## What is in it

| Document | Purpose |
|---|---|
| [spec/index.md](spec/index.md) | Entry point: summary, reading order and conformance. |
| [spec/identifier.md](spec/identifier.md) | Country, ISO code, native name, description, where it is found, references. |
| [spec/format.md](spec/format.md) | The written format and the normalization (compact) rule. |
| [spec/requirements.md](spec/requirements.md) | Numbered, testable requirements in RFC 2119 language. |
| [spec/algorithm.md](spec/algorithm.md) | The validation algorithm, step by step, in language-neutral pseudocode. |
| [spec/test-vectors.md](spec/test-vectors.md) | Every worked example and every compact example. |
| [spec/traceability.md](spec/traceability.md) | Each requirement mapped to the vectors that test it. |
| [spec/glossary.md](spec/glossary.md) | Terms used in this specification. |
| [spec/decisions.md](spec/decisions.md) | Design decisions, in ADR style. |
| [spec/change-workflow.md](spec/change-workflow.md) | How to change this specification and its implementations together. |
| [test-vectors.json](test-vectors.json) | The test vectors, machine-readable. |

Start with [spec/index.md](spec/index.md).

## The identifier at a glance

| | |
|---|---|
| Country | Indonesia, ISO 3166 code `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Example | `3171 0145 0180 0001` (compact form `3171014501800001`) |
| Check digit | none published; format rules only |

Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.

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

| Language | Package |
|---|---|
| Rust | [indonesia-nomor-induk-kependudukan-with-rust](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-rust) |
| TypeScript | [indonesia-nomor-induk-kependudukan-with-typescript](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-typescript) |
| C# | [indonesia-nomor-induk-kependudukan-with-csharp](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-csharp) |
| Java | [indonesia-nomor-induk-kependudukan-with-java](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-java) |
| Go | [indonesia-nomor-induk-kependudukan-with-go](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-go) |
| Python | [indonesia-nomor-induk-kependudukan-with-python](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-python) |
| JavaScript | [indonesia-nomor-induk-kependudukan-with-javascript](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-javascript) |
| Elixir | [indonesia-nomor-induk-kependudukan-with-elixir](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-elixir) |
| C | [indonesia-nomor-induk-kependudukan-with-c](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-c) |
| C++ | [indonesia-nomor-induk-kependudukan-with-cpp](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-cpp) |
| PHP | [indonesia-nomor-induk-kependudukan-with-php](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-php) |
| Swift | [indonesia-nomor-induk-kependudukan-with-swift](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-swift) |
| Kotlin | [indonesia-nomor-induk-kependudukan-with-kotlin](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-kotlin) |
| Ruby | [indonesia-nomor-induk-kependudukan-with-ruby](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-ruby) |
| Zig | [indonesia-nomor-induk-kependudukan-with-zig](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
