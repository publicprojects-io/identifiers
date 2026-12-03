---
title: "latvija-personas-kods-with-specifications"
identifier: latvija-personas-kods
version: 0.1.0
status: accepted
---

# latvija-personas-kods-with-specifications

The language-neutral, implementation-ready specification of the **Personal Code** of
**Latvia** — Personas kods (Latvija).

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
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Example | `161175-19997` (compact form `16117519997`) |
| Check digit | yes |

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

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
| Rust | [latvija-personas-kods-with-rust](https://github.com/publicprojects-io/latvija-personas-kods-with-rust) |
| TypeScript | [latvija-personas-kods-with-typescript](https://github.com/publicprojects-io/latvija-personas-kods-with-typescript) |
| C# | [latvija-personas-kods-with-csharp](https://github.com/publicprojects-io/latvija-personas-kods-with-csharp) |
| Java | [latvija-personas-kods-with-java](https://github.com/publicprojects-io/latvija-personas-kods-with-java) |
| Go | [latvija-personas-kods-with-go](https://github.com/publicprojects-io/latvija-personas-kods-with-go) |
| Python | [latvija-personas-kods-with-python](https://github.com/publicprojects-io/latvija-personas-kods-with-python) |
| JavaScript | [latvija-personas-kods-with-javascript](https://github.com/publicprojects-io/latvija-personas-kods-with-javascript) |
| Elixir | [latvija-personas-kods-with-elixir](https://github.com/publicprojects-io/latvija-personas-kods-with-elixir) |
| C | [latvija-personas-kods-with-c](https://github.com/publicprojects-io/latvija-personas-kods-with-c) |
| C++ | [latvija-personas-kods-with-cpp](https://github.com/publicprojects-io/latvija-personas-kods-with-cpp) |
| PHP | [latvija-personas-kods-with-php](https://github.com/publicprojects-io/latvija-personas-kods-with-php) |
| Swift | [latvija-personas-kods-with-swift](https://github.com/publicprojects-io/latvija-personas-kods-with-swift) |
| Kotlin | [latvija-personas-kods-with-kotlin](https://github.com/publicprojects-io/latvija-personas-kods-with-kotlin) |
| Ruby | [latvija-personas-kods-with-ruby](https://github.com/publicprojects-io/latvija-personas-kods-with-ruby) |
| Zig | [latvija-personas-kods-with-zig](https://github.com/publicprojects-io/latvija-personas-kods-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
