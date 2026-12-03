---
title: "guatemala-codigo-unico-de-identificacion-with-specifications"
identifier: guatemala-codigo-unico-de-identificacion
version: 0.1.0
status: accepted
---

# guatemala-codigo-unico-de-identificacion-with-specifications

The language-neutral, implementation-ready specification of the **Unique Identification Code (CUI)** of
**Guatemala** — Código Único de Identificación (CUI) (Guatemala).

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
| Country | Guatemala, ISO 3166 code `GT` |
| Identifier | Unique Identification Code (CUI) |
| Native name | Código Único de Identificación (CUI) |
| Example | `2643 13860 0101` (compact form `2643138600101`) |
| Check digit | none published; format rules only |

Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the department and the municipality are checked, not the check digit.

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
| Rust | [guatemala-codigo-unico-de-identificacion-with-rust](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-rust) |
| TypeScript | [guatemala-codigo-unico-de-identificacion-with-typescript](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-typescript) |
| C# | [guatemala-codigo-unico-de-identificacion-with-csharp](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-csharp) |
| Java | [guatemala-codigo-unico-de-identificacion-with-java](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-java) |
| Go | [guatemala-codigo-unico-de-identificacion-with-go](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-go) |
| Python | [guatemala-codigo-unico-de-identificacion-with-python](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-python) |
| JavaScript | [guatemala-codigo-unico-de-identificacion-with-javascript](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-javascript) |
| Elixir | [guatemala-codigo-unico-de-identificacion-with-elixir](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-elixir) |
| C | [guatemala-codigo-unico-de-identificacion-with-c](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-c) |
| C++ | [guatemala-codigo-unico-de-identificacion-with-cpp](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-cpp) |
| PHP | [guatemala-codigo-unico-de-identificacion-with-php](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-php) |
| Swift | [guatemala-codigo-unico-de-identificacion-with-swift](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-swift) |
| Kotlin | [guatemala-codigo-unico-de-identificacion-with-kotlin](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-kotlin) |
| Ruby | [guatemala-codigo-unico-de-identificacion-with-ruby](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-ruby) |
| Zig | [guatemala-codigo-unico-de-identificacion-with-zig](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
