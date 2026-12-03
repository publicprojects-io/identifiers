---
title: "belgique-numero-de-registre-national-with-specifications"
identifier: belgique-numero-de-registre-national
version: 0.1.0
status: accepted
---

# belgique-numero-de-registre-national-with-specifications

The language-neutral, implementation-ready specification of the **National Register Number (NRN)** of
**Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien).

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
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Example | `85.07.30-033.28` (compact form `85073003328`) |
| Check digit | yes |

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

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
| Rust | [belgique-numero-de-registre-national-with-rust](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-rust) |
| TypeScript | [belgique-numero-de-registre-national-with-typescript](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-typescript) |
| C# | [belgique-numero-de-registre-national-with-csharp](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-csharp) |
| Java | [belgique-numero-de-registre-national-with-java](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-java) |
| Go | [belgique-numero-de-registre-national-with-go](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-go) |
| Python | [belgique-numero-de-registre-national-with-python](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-python) |
| JavaScript | [belgique-numero-de-registre-national-with-javascript](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-javascript) |
| Elixir | [belgique-numero-de-registre-national-with-elixir](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-elixir) |
| C | [belgique-numero-de-registre-national-with-c](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-c) |
| C++ | [belgique-numero-de-registre-national-with-cpp](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-cpp) |
| PHP | [belgique-numero-de-registre-national-with-php](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-php) |
| Swift | [belgique-numero-de-registre-national-with-swift](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-swift) |
| Kotlin | [belgique-numero-de-registre-national-with-kotlin](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-kotlin) |
| Ruby | [belgique-numero-de-registre-national-with-ruby](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-ruby) |
| Zig | [belgique-numero-de-registre-national-with-zig](https://github.com/publicprojects-io/belgique-numero-de-registre-national-with-zig) |

## Privacy

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. The test vectors are examples from published documentation and tests, not real
people's identifiers.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
