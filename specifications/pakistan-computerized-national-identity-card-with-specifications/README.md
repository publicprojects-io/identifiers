---
title: "pakistan-computerized-national-identity-card-with-specifications"
identifier: pakistan-computerized-national-identity-card
version: 0.1.0
status: accepted
---

# pakistan-computerized-national-identity-card-with-specifications

The language-neutral, implementation-ready specification of the **Computerized National Identity Card Number (CNIC)** of
**Pakistan** — قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) (پاکستان (Pākistān)).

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
| Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Example | `35202-1234567-1` (compact form `3520212345671`) |
| Check digit | none published; format rules only |

Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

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
| Rust | [pakistan-computerized-national-identity-card-with-rust](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-rust) |
| TypeScript | [pakistan-computerized-national-identity-card-with-typescript](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-typescript) |
| C# | [pakistan-computerized-national-identity-card-with-csharp](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-csharp) |
| Java | [pakistan-computerized-national-identity-card-with-java](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-java) |
| Go | [pakistan-computerized-national-identity-card-with-go](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-go) |
| Python | [pakistan-computerized-national-identity-card-with-python](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-python) |
| JavaScript | [pakistan-computerized-national-identity-card-with-javascript](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-javascript) |
| Elixir | [pakistan-computerized-national-identity-card-with-elixir](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-elixir) |
| C | [pakistan-computerized-national-identity-card-with-c](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-c) |
| C++ | [pakistan-computerized-national-identity-card-with-cpp](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-cpp) |
| PHP | [pakistan-computerized-national-identity-card-with-php](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-php) |
| Swift | [pakistan-computerized-national-identity-card-with-swift](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-swift) |
| Kotlin | [pakistan-computerized-national-identity-card-with-kotlin](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-kotlin) |
| Ruby | [pakistan-computerized-national-identity-card-with-ruby](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-ruby) |
| Zig | [pakistan-computerized-national-identity-card-with-zig](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
