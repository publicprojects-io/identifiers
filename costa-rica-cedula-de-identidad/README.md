# Identity Card Number (Costa Rica)

Validate the **Identity Card Number** of **Costa Rica** — Cédula de Identidad (Cédula de Persona Física) (Costa Rica) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Costa Rica, ISO 3166 code `CR` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad (Cédula de Persona Física) |
| Example | `1-0613-0584` (compact form `106130584`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

**Where to find it:** Printed on the cédula issued by the Tribunal Supremo de Elecciones, and used for tax, banking and health services.

## Format and validation rules

**Format:** A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

**Rules:** A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/costa-rica-cedula-de-identidad-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/costa-rica-cedula-de-identidad-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/costa-rica-cedula-de-identidad-with-specifications/test-vectors.json)
- [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`costa-rica-cedula-de-identidad-c`](costa-rica-cedula-de-identidad-c/) | [README](costa-rica-cedula-de-identidad-c/README.md) | [spec](costa-rica-cedula-de-identidad-c/spec/index.md) |
| C++ | [`costa-rica-cedula-de-identidad-cpp`](costa-rica-cedula-de-identidad-cpp/) | [README](costa-rica-cedula-de-identidad-cpp/README.md) | [spec](costa-rica-cedula-de-identidad-cpp/spec/index.md) |
| C# | [`costa-rica-cedula-de-identidad-csharp`](costa-rica-cedula-de-identidad-csharp/) | [README](costa-rica-cedula-de-identidad-csharp/README.md) | [spec](costa-rica-cedula-de-identidad-csharp/spec/index.md) |
| Elixir | [`costa-rica-cedula-de-identidad-elixir`](costa-rica-cedula-de-identidad-elixir/) | [README](costa-rica-cedula-de-identidad-elixir/README.md) | [spec](costa-rica-cedula-de-identidad-elixir/spec/index.md) |
| Go | [`costa-rica-cedula-de-identidad-go`](costa-rica-cedula-de-identidad-go/) | [README](costa-rica-cedula-de-identidad-go/README.md) | [spec](costa-rica-cedula-de-identidad-go/spec/index.md) |
| Java | [`costa-rica-cedula-de-identidad-java`](costa-rica-cedula-de-identidad-java/) | [README](costa-rica-cedula-de-identidad-java/README.md) | [spec](costa-rica-cedula-de-identidad-java/spec/index.md) |
| JavaScript | [`costa-rica-cedula-de-identidad-javascript`](costa-rica-cedula-de-identidad-javascript/) | [README](costa-rica-cedula-de-identidad-javascript/README.md) | [spec](costa-rica-cedula-de-identidad-javascript/spec/index.md) |
| Kotlin | [`costa-rica-cedula-de-identidad-kotlin`](costa-rica-cedula-de-identidad-kotlin/) | [README](costa-rica-cedula-de-identidad-kotlin/README.md) | [spec](costa-rica-cedula-de-identidad-kotlin/spec/index.md) |
| PHP | [`costa-rica-cedula-de-identidad-php`](costa-rica-cedula-de-identidad-php/) | [README](costa-rica-cedula-de-identidad-php/README.md) | [spec](costa-rica-cedula-de-identidad-php/spec/index.md) |
| Python | [`costa-rica-cedula-de-identidad-python`](costa-rica-cedula-de-identidad-python/) | [README](costa-rica-cedula-de-identidad-python/README.md) | [spec](costa-rica-cedula-de-identidad-python/spec/index.md) |
| Ruby | [`costa-rica-cedula-de-identidad-ruby`](costa-rica-cedula-de-identidad-ruby/) | [README](costa-rica-cedula-de-identidad-ruby/README.md) | [spec](costa-rica-cedula-de-identidad-ruby/spec/index.md) |
| Rust | [`costa-rica-cedula-de-identidad-rust`](costa-rica-cedula-de-identidad-rust/) | [README](costa-rica-cedula-de-identidad-rust/README.md) | [spec](costa-rica-cedula-de-identidad-rust/spec/index.md) |
| Swift | [`costa-rica-cedula-de-identidad-swift`](costa-rica-cedula-de-identidad-swift/) | [README](costa-rica-cedula-de-identidad-swift/README.md) | [spec](costa-rica-cedula-de-identidad-swift/spec/index.md) |
| TypeScript | [`costa-rica-cedula-de-identidad-typescript`](costa-rica-cedula-de-identidad-typescript/) | [README](costa-rica-cedula-de-identidad-typescript/README.md) | [spec](costa-rica-cedula-de-identidad-typescript/spec/index.md) |
| Zig | [`costa-rica-cedula-de-identidad-zig`](costa-rica-cedula-de-identidad-zig/) | [README](costa-rica-cedula-de-identidad-zig/README.md) | [spec](costa-rica-cedula-de-identidad-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
