---
title: "colombia-cedula-de-ciudadania-with-specifications"
identifier: colombia-cedula-de-ciudadania
version: 0.1.0
status: accepted
---

# colombia-cedula-de-ciudadania-with-specifications

The language-neutral, implementation-ready specification of the **Citizenship Card Number** of
**Colombia** — Cédula de Ciudadanía (Colombia).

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
| Country | Colombia, ISO 3166 code `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Example | `1.020.304.050` (compact form `1020304050`) |
| Check digit | none published; format rules only |

Six to ten digits, usually written with dots as thousands separators. There is no check digit.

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
| Rust | [colombia-cedula-de-ciudadania-with-rust](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-rust) |
| TypeScript | [colombia-cedula-de-ciudadania-with-typescript](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-typescript) |
| C# | [colombia-cedula-de-ciudadania-with-csharp](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-csharp) |
| Java | [colombia-cedula-de-ciudadania-with-java](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-java) |
| Go | [colombia-cedula-de-ciudadania-with-go](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-go) |
| Python | [colombia-cedula-de-ciudadania-with-python](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-python) |
| JavaScript | [colombia-cedula-de-ciudadania-with-javascript](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-javascript) |
| Elixir | [colombia-cedula-de-ciudadania-with-elixir](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-elixir) |
| C | [colombia-cedula-de-ciudadania-with-c](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-c) |
| C++ | [colombia-cedula-de-ciudadania-with-cpp](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-cpp) |
| PHP | [colombia-cedula-de-ciudadania-with-php](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-php) |
| Swift | [colombia-cedula-de-ciudadania-with-swift](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-swift) |
| Kotlin | [colombia-cedula-de-ciudadania-with-kotlin](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-kotlin) |
| Ruby | [colombia-cedula-de-ciudadania-with-ruby](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-ruby) |
| Zig | [colombia-cedula-de-ciudadania-with-zig](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
