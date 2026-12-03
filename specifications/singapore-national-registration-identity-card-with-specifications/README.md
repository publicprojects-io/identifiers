---
title: "singapore-national-registration-identity-card-with-specifications"
identifier: singapore-national-registration-identity-card
version: 0.1.0
status: accepted
---

# singapore-national-registration-identity-card-with-specifications

The language-neutral, implementation-ready specification of the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of
**Singapore**.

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
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Example | `S1234567D` (compact form `S1234567D`) |
| Check digit | yes |

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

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
| Rust | [singapore-national-registration-identity-card-with-rust](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-rust) |
| TypeScript | [singapore-national-registration-identity-card-with-typescript](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-typescript) |
| C# | [singapore-national-registration-identity-card-with-csharp](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-csharp) |
| Java | [singapore-national-registration-identity-card-with-java](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-java) |
| Go | [singapore-national-registration-identity-card-with-go](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-go) |
| Python | [singapore-national-registration-identity-card-with-python](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-python) |
| JavaScript | [singapore-national-registration-identity-card-with-javascript](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-javascript) |
| Elixir | [singapore-national-registration-identity-card-with-elixir](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-elixir) |
| C | [singapore-national-registration-identity-card-with-c](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-c) |
| C++ | [singapore-national-registration-identity-card-with-cpp](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-cpp) |
| PHP | [singapore-national-registration-identity-card-with-php](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-php) |
| Swift | [singapore-national-registration-identity-card-with-swift](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-swift) |
| Kotlin | [singapore-national-registration-identity-card-with-kotlin](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-kotlin) |
| Ruby | [singapore-national-registration-identity-card-with-ruby](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-ruby) |
| Zig | [singapore-national-registration-identity-card-with-zig](https://github.com/publicprojects-io/singapore-national-registration-identity-card-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
