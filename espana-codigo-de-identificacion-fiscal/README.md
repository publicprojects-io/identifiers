# Tax Identification Number (Spain)

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Example | `12345678Z` (compact form `12345678Z`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

## Format and validation rules

**Format:** 9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

**Rules:** Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/espana-codigo-de-identificacion-fiscal-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/espana-codigo-de-identificacion-fiscal-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/espana-codigo-de-identificacion-fiscal-with-specifications/test-vectors.json)
- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`espana-codigo-de-identificacion-fiscal-c`](espana-codigo-de-identificacion-fiscal-c/) | [README](espana-codigo-de-identificacion-fiscal-c/README.md) | [spec](espana-codigo-de-identificacion-fiscal-c/spec/index.md) |
| C++ | [`espana-codigo-de-identificacion-fiscal-cpp`](espana-codigo-de-identificacion-fiscal-cpp/) | [README](espana-codigo-de-identificacion-fiscal-cpp/README.md) | [spec](espana-codigo-de-identificacion-fiscal-cpp/spec/index.md) |
| C# | [`espana-codigo-de-identificacion-fiscal-csharp`](espana-codigo-de-identificacion-fiscal-csharp/) | [README](espana-codigo-de-identificacion-fiscal-csharp/README.md) | [spec](espana-codigo-de-identificacion-fiscal-csharp/spec/index.md) |
| Elixir | [`espana-codigo-de-identificacion-fiscal-elixir`](espana-codigo-de-identificacion-fiscal-elixir/) | [README](espana-codigo-de-identificacion-fiscal-elixir/README.md) | [spec](espana-codigo-de-identificacion-fiscal-elixir/spec/index.md) |
| Go | [`espana-codigo-de-identificacion-fiscal-go`](espana-codigo-de-identificacion-fiscal-go/) | [README](espana-codigo-de-identificacion-fiscal-go/README.md) | [spec](espana-codigo-de-identificacion-fiscal-go/spec/index.md) |
| Java | [`espana-codigo-de-identificacion-fiscal-java`](espana-codigo-de-identificacion-fiscal-java/) | [README](espana-codigo-de-identificacion-fiscal-java/README.md) | [spec](espana-codigo-de-identificacion-fiscal-java/spec/index.md) |
| JavaScript | [`espana-codigo-de-identificacion-fiscal-javascript`](espana-codigo-de-identificacion-fiscal-javascript/) | [README](espana-codigo-de-identificacion-fiscal-javascript/README.md) | [spec](espana-codigo-de-identificacion-fiscal-javascript/spec/index.md) |
| Kotlin | [`espana-codigo-de-identificacion-fiscal-kotlin`](espana-codigo-de-identificacion-fiscal-kotlin/) | [README](espana-codigo-de-identificacion-fiscal-kotlin/README.md) | [spec](espana-codigo-de-identificacion-fiscal-kotlin/spec/index.md) |
| PHP | [`espana-codigo-de-identificacion-fiscal-php`](espana-codigo-de-identificacion-fiscal-php/) | [README](espana-codigo-de-identificacion-fiscal-php/README.md) | [spec](espana-codigo-de-identificacion-fiscal-php/spec/index.md) |
| Python | [`espana-codigo-de-identificacion-fiscal-python`](espana-codigo-de-identificacion-fiscal-python/) | [README](espana-codigo-de-identificacion-fiscal-python/README.md) | [spec](espana-codigo-de-identificacion-fiscal-python/spec/index.md) |
| Ruby | [`espana-codigo-de-identificacion-fiscal-ruby`](espana-codigo-de-identificacion-fiscal-ruby/) | [README](espana-codigo-de-identificacion-fiscal-ruby/README.md) | [spec](espana-codigo-de-identificacion-fiscal-ruby/spec/index.md) |
| Rust | [`espana-codigo-de-identificacion-fiscal-rust`](espana-codigo-de-identificacion-fiscal-rust/) | [README](espana-codigo-de-identificacion-fiscal-rust/README.md) | [spec](espana-codigo-de-identificacion-fiscal-rust/spec/index.md) |
| Swift | [`espana-codigo-de-identificacion-fiscal-swift`](espana-codigo-de-identificacion-fiscal-swift/) | [README](espana-codigo-de-identificacion-fiscal-swift/README.md) | [spec](espana-codigo-de-identificacion-fiscal-swift/spec/index.md) |
| TypeScript | [`espana-codigo-de-identificacion-fiscal-typescript`](espana-codigo-de-identificacion-fiscal-typescript/) | [README](espana-codigo-de-identificacion-fiscal-typescript/README.md) | [spec](espana-codigo-de-identificacion-fiscal-typescript/spec/index.md) |
| Zig | [`espana-codigo-de-identificacion-fiscal-zig`](espana-codigo-de-identificacion-fiscal-zig/) | [README](espana-codigo-de-identificacion-fiscal-zig/README.md) | [spec](espana-codigo-de-identificacion-fiscal-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
