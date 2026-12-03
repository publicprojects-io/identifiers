---
title: "espana-codigo-de-identificacion-fiscal-with-specifications"
identifier: espana-codigo-de-identificacion-fiscal
version: 0.1.0
status: accepted
---

# espana-codigo-de-identificacion-fiscal-with-specifications

The language-neutral, implementation-ready specification of the **Tax Identification Number** of
**Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España).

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
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Example | `12345678Z` (compact form `12345678Z`) |
| Check digit | yes |

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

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
| Rust | [espana-codigo-de-identificacion-fiscal-with-rust](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-rust) |
| TypeScript | [espana-codigo-de-identificacion-fiscal-with-typescript](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-typescript) |
| C# | [espana-codigo-de-identificacion-fiscal-with-csharp](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-csharp) |
| Java | [espana-codigo-de-identificacion-fiscal-with-java](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-java) |
| Go | [espana-codigo-de-identificacion-fiscal-with-go](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-go) |
| Python | [espana-codigo-de-identificacion-fiscal-with-python](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-python) |
| JavaScript | [espana-codigo-de-identificacion-fiscal-with-javascript](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-javascript) |
| Elixir | [espana-codigo-de-identificacion-fiscal-with-elixir](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-elixir) |
| C | [espana-codigo-de-identificacion-fiscal-with-c](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-c) |
| C++ | [espana-codigo-de-identificacion-fiscal-with-cpp](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-cpp) |
| PHP | [espana-codigo-de-identificacion-fiscal-with-php](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-php) |
| Swift | [espana-codigo-de-identificacion-fiscal-with-swift](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-swift) |
| Kotlin | [espana-codigo-de-identificacion-fiscal-with-kotlin](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-kotlin) |
| Ruby | [espana-codigo-de-identificacion-fiscal-with-ruby](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-ruby) |
| Zig | [espana-codigo-de-identificacion-fiscal-with-zig](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
