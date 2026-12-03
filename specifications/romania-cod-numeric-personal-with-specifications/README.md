---
title: "romania-cod-numeric-personal-with-specifications"
identifier: romania-cod-numeric-personal
version: 0.1.0
status: accepted
---

# romania-cod-numeric-personal-with-specifications

The language-neutral, implementation-ready specification of the **Personal Numerical Code (CNP)** of
**Romania** — Cod Numeric Personal (CNP) (România).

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
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Example | `1800101221144` (compact form `1800101221144`) |
| Check digit | yes |

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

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
| Rust | [romania-cod-numeric-personal-with-rust](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-rust) |
| TypeScript | [romania-cod-numeric-personal-with-typescript](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-typescript) |
| C# | [romania-cod-numeric-personal-with-csharp](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-csharp) |
| Java | [romania-cod-numeric-personal-with-java](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-java) |
| Go | [romania-cod-numeric-personal-with-go](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-go) |
| Python | [romania-cod-numeric-personal-with-python](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-python) |
| JavaScript | [romania-cod-numeric-personal-with-javascript](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-javascript) |
| Elixir | [romania-cod-numeric-personal-with-elixir](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-elixir) |
| C | [romania-cod-numeric-personal-with-c](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-c) |
| C++ | [romania-cod-numeric-personal-with-cpp](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-cpp) |
| PHP | [romania-cod-numeric-personal-with-php](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-php) |
| Swift | [romania-cod-numeric-personal-with-swift](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-swift) |
| Kotlin | [romania-cod-numeric-personal-with-kotlin](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-kotlin) |
| Ruby | [romania-cod-numeric-personal-with-ruby](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-ruby) |
| Zig | [romania-cod-numeric-personal-with-zig](https://github.com/publicprojects-io/romania-cod-numeric-personal-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
