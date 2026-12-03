# Tax Identification Number (NIF) (Portugal)

Validate the **Tax Identification Number (NIF)** of **Portugal** — Número de Identificação Fiscal (NIF) (Portugal) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Portugal, ISO 3166 code `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Example | `123456789` (compact form `123456789`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

**Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

## Format and validation rules

**Format:** 9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

**Rules:** Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/portugal-numero-de-identificacao-fiscal-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/portugal-numero-de-identificacao-fiscal-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/portugal-numero-de-identificacao-fiscal-with-specifications/test-vectors.json)
- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`portugal-numero-de-identificacao-fiscal-c`](portugal-numero-de-identificacao-fiscal-c/) | [README](portugal-numero-de-identificacao-fiscal-c/README.md) | [spec](portugal-numero-de-identificacao-fiscal-c/spec/index.md) |
| C++ | [`portugal-numero-de-identificacao-fiscal-cpp`](portugal-numero-de-identificacao-fiscal-cpp/) | [README](portugal-numero-de-identificacao-fiscal-cpp/README.md) | [spec](portugal-numero-de-identificacao-fiscal-cpp/spec/index.md) |
| C# | [`portugal-numero-de-identificacao-fiscal-csharp`](portugal-numero-de-identificacao-fiscal-csharp/) | [README](portugal-numero-de-identificacao-fiscal-csharp/README.md) | [spec](portugal-numero-de-identificacao-fiscal-csharp/spec/index.md) |
| Elixir | [`portugal-numero-de-identificacao-fiscal-elixir`](portugal-numero-de-identificacao-fiscal-elixir/) | [README](portugal-numero-de-identificacao-fiscal-elixir/README.md) | [spec](portugal-numero-de-identificacao-fiscal-elixir/spec/index.md) |
| Go | [`portugal-numero-de-identificacao-fiscal-go`](portugal-numero-de-identificacao-fiscal-go/) | [README](portugal-numero-de-identificacao-fiscal-go/README.md) | [spec](portugal-numero-de-identificacao-fiscal-go/spec/index.md) |
| Java | [`portugal-numero-de-identificacao-fiscal-java`](portugal-numero-de-identificacao-fiscal-java/) | [README](portugal-numero-de-identificacao-fiscal-java/README.md) | [spec](portugal-numero-de-identificacao-fiscal-java/spec/index.md) |
| JavaScript | [`portugal-numero-de-identificacao-fiscal-javascript`](portugal-numero-de-identificacao-fiscal-javascript/) | [README](portugal-numero-de-identificacao-fiscal-javascript/README.md) | [spec](portugal-numero-de-identificacao-fiscal-javascript/spec/index.md) |
| Kotlin | [`portugal-numero-de-identificacao-fiscal-kotlin`](portugal-numero-de-identificacao-fiscal-kotlin/) | [README](portugal-numero-de-identificacao-fiscal-kotlin/README.md) | [spec](portugal-numero-de-identificacao-fiscal-kotlin/spec/index.md) |
| PHP | [`portugal-numero-de-identificacao-fiscal-php`](portugal-numero-de-identificacao-fiscal-php/) | [README](portugal-numero-de-identificacao-fiscal-php/README.md) | [spec](portugal-numero-de-identificacao-fiscal-php/spec/index.md) |
| Python | [`portugal-numero-de-identificacao-fiscal-python`](portugal-numero-de-identificacao-fiscal-python/) | [README](portugal-numero-de-identificacao-fiscal-python/README.md) | [spec](portugal-numero-de-identificacao-fiscal-python/spec/index.md) |
| Ruby | [`portugal-numero-de-identificacao-fiscal-ruby`](portugal-numero-de-identificacao-fiscal-ruby/) | [README](portugal-numero-de-identificacao-fiscal-ruby/README.md) | [spec](portugal-numero-de-identificacao-fiscal-ruby/spec/index.md) |
| Rust | [`portugal-numero-de-identificacao-fiscal-rust`](portugal-numero-de-identificacao-fiscal-rust/) | [README](portugal-numero-de-identificacao-fiscal-rust/README.md) | [spec](portugal-numero-de-identificacao-fiscal-rust/spec/index.md) |
| Swift | [`portugal-numero-de-identificacao-fiscal-swift`](portugal-numero-de-identificacao-fiscal-swift/) | [README](portugal-numero-de-identificacao-fiscal-swift/README.md) | [spec](portugal-numero-de-identificacao-fiscal-swift/spec/index.md) |
| TypeScript | [`portugal-numero-de-identificacao-fiscal-typescript`](portugal-numero-de-identificacao-fiscal-typescript/) | [README](portugal-numero-de-identificacao-fiscal-typescript/README.md) | [spec](portugal-numero-de-identificacao-fiscal-typescript/spec/index.md) |
| Zig | [`portugal-numero-de-identificacao-fiscal-zig`](portugal-numero-de-identificacao-fiscal-zig/) | [README](portugal-numero-de-identificacao-fiscal-zig/README.md) | [spec](portugal-numero-de-identificacao-fiscal-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
