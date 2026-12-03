# Unique Labour Identification Code (CUIL) (Argentina)

Validate the **Unique Labour Identification Code (CUIL)** of **Argentina** — Código Único de Identificación Laboral (CUIL) (Argentina) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Argentina, ISO 3166 code `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Example | `20-12345678-6` (compact form `20123456786`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

**Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

## Format and validation rules

**Format:** Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

**Rules:** Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/argentina-codigo-unico-de-identificacion-laboral-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/argentina-codigo-unico-de-identificacion-laboral-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/argentina-codigo-unico-de-identificacion-laboral-with-specifications/test-vectors.json)
- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`argentina-codigo-unico-de-identificacion-laboral-c`](argentina-codigo-unico-de-identificacion-laboral-c/) | [README](argentina-codigo-unico-de-identificacion-laboral-c/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-c/spec/index.md) |
| C++ | [`argentina-codigo-unico-de-identificacion-laboral-cpp`](argentina-codigo-unico-de-identificacion-laboral-cpp/) | [README](argentina-codigo-unico-de-identificacion-laboral-cpp/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-cpp/spec/index.md) |
| C# | [`argentina-codigo-unico-de-identificacion-laboral-csharp`](argentina-codigo-unico-de-identificacion-laboral-csharp/) | [README](argentina-codigo-unico-de-identificacion-laboral-csharp/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-csharp/spec/index.md) |
| Elixir | [`argentina-codigo-unico-de-identificacion-laboral-elixir`](argentina-codigo-unico-de-identificacion-laboral-elixir/) | [README](argentina-codigo-unico-de-identificacion-laboral-elixir/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-elixir/spec/index.md) |
| Go | [`argentina-codigo-unico-de-identificacion-laboral-go`](argentina-codigo-unico-de-identificacion-laboral-go/) | [README](argentina-codigo-unico-de-identificacion-laboral-go/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-go/spec/index.md) |
| Java | [`argentina-codigo-unico-de-identificacion-laboral-java`](argentina-codigo-unico-de-identificacion-laboral-java/) | [README](argentina-codigo-unico-de-identificacion-laboral-java/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-java/spec/index.md) |
| JavaScript | [`argentina-codigo-unico-de-identificacion-laboral-javascript`](argentina-codigo-unico-de-identificacion-laboral-javascript/) | [README](argentina-codigo-unico-de-identificacion-laboral-javascript/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-javascript/spec/index.md) |
| Kotlin | [`argentina-codigo-unico-de-identificacion-laboral-kotlin`](argentina-codigo-unico-de-identificacion-laboral-kotlin/) | [README](argentina-codigo-unico-de-identificacion-laboral-kotlin/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-kotlin/spec/index.md) |
| PHP | [`argentina-codigo-unico-de-identificacion-laboral-php`](argentina-codigo-unico-de-identificacion-laboral-php/) | [README](argentina-codigo-unico-de-identificacion-laboral-php/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-php/spec/index.md) |
| Python | [`argentina-codigo-unico-de-identificacion-laboral-python`](argentina-codigo-unico-de-identificacion-laboral-python/) | [README](argentina-codigo-unico-de-identificacion-laboral-python/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-python/spec/index.md) |
| Ruby | [`argentina-codigo-unico-de-identificacion-laboral-ruby`](argentina-codigo-unico-de-identificacion-laboral-ruby/) | [README](argentina-codigo-unico-de-identificacion-laboral-ruby/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-ruby/spec/index.md) |
| Rust | [`argentina-codigo-unico-de-identificacion-laboral-rust`](argentina-codigo-unico-de-identificacion-laboral-rust/) | [README](argentina-codigo-unico-de-identificacion-laboral-rust/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-rust/spec/index.md) |
| Swift | [`argentina-codigo-unico-de-identificacion-laboral-swift`](argentina-codigo-unico-de-identificacion-laboral-swift/) | [README](argentina-codigo-unico-de-identificacion-laboral-swift/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-swift/spec/index.md) |
| TypeScript | [`argentina-codigo-unico-de-identificacion-laboral-typescript`](argentina-codigo-unico-de-identificacion-laboral-typescript/) | [README](argentina-codigo-unico-de-identificacion-laboral-typescript/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-typescript/spec/index.md) |
| Zig | [`argentina-codigo-unico-de-identificacion-laboral-zig`](argentina-codigo-unico-de-identificacion-laboral-zig/) | [README](argentina-codigo-unico-de-identificacion-laboral-zig/README.md) | [spec](argentina-codigo-unico-de-identificacion-laboral-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
