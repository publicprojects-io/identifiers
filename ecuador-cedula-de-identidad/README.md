# Identity Card Number (Ecuador)

Validate the **Identity Card Number** of **Ecuador** — Cédula de Identidad (Ecuador) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Ecuador, ISO 3166 code `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
| Example | `1710034065` (compact form `1710034065`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

## Format and validation rules

**Format:** Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Rules:** Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/ecuador-cedula-de-identidad-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/ecuador-cedula-de-identidad-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/ecuador-cedula-de-identidad-with-specifications/test-vectors.json)
- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`ecuador-cedula-de-identidad-c`](ecuador-cedula-de-identidad-c/) | [README](ecuador-cedula-de-identidad-c/README.md) | [spec](ecuador-cedula-de-identidad-c/spec/index.md) |
| C++ | [`ecuador-cedula-de-identidad-cpp`](ecuador-cedula-de-identidad-cpp/) | [README](ecuador-cedula-de-identidad-cpp/README.md) | [spec](ecuador-cedula-de-identidad-cpp/spec/index.md) |
| C# | [`ecuador-cedula-de-identidad-csharp`](ecuador-cedula-de-identidad-csharp/) | [README](ecuador-cedula-de-identidad-csharp/README.md) | [spec](ecuador-cedula-de-identidad-csharp/spec/index.md) |
| Elixir | [`ecuador-cedula-de-identidad-elixir`](ecuador-cedula-de-identidad-elixir/) | [README](ecuador-cedula-de-identidad-elixir/README.md) | [spec](ecuador-cedula-de-identidad-elixir/spec/index.md) |
| Go | [`ecuador-cedula-de-identidad-go`](ecuador-cedula-de-identidad-go/) | [README](ecuador-cedula-de-identidad-go/README.md) | [spec](ecuador-cedula-de-identidad-go/spec/index.md) |
| Java | [`ecuador-cedula-de-identidad-java`](ecuador-cedula-de-identidad-java/) | [README](ecuador-cedula-de-identidad-java/README.md) | [spec](ecuador-cedula-de-identidad-java/spec/index.md) |
| JavaScript | [`ecuador-cedula-de-identidad-javascript`](ecuador-cedula-de-identidad-javascript/) | [README](ecuador-cedula-de-identidad-javascript/README.md) | [spec](ecuador-cedula-de-identidad-javascript/spec/index.md) |
| Kotlin | [`ecuador-cedula-de-identidad-kotlin`](ecuador-cedula-de-identidad-kotlin/) | [README](ecuador-cedula-de-identidad-kotlin/README.md) | [spec](ecuador-cedula-de-identidad-kotlin/spec/index.md) |
| PHP | [`ecuador-cedula-de-identidad-php`](ecuador-cedula-de-identidad-php/) | [README](ecuador-cedula-de-identidad-php/README.md) | [spec](ecuador-cedula-de-identidad-php/spec/index.md) |
| Python | [`ecuador-cedula-de-identidad-python`](ecuador-cedula-de-identidad-python/) | [README](ecuador-cedula-de-identidad-python/README.md) | [spec](ecuador-cedula-de-identidad-python/spec/index.md) |
| Ruby | [`ecuador-cedula-de-identidad-ruby`](ecuador-cedula-de-identidad-ruby/) | [README](ecuador-cedula-de-identidad-ruby/README.md) | [spec](ecuador-cedula-de-identidad-ruby/spec/index.md) |
| Rust | [`ecuador-cedula-de-identidad-rust`](ecuador-cedula-de-identidad-rust/) | [README](ecuador-cedula-de-identidad-rust/README.md) | [spec](ecuador-cedula-de-identidad-rust/spec/index.md) |
| Swift | [`ecuador-cedula-de-identidad-swift`](ecuador-cedula-de-identidad-swift/) | [README](ecuador-cedula-de-identidad-swift/README.md) | [spec](ecuador-cedula-de-identidad-swift/spec/index.md) |
| TypeScript | [`ecuador-cedula-de-identidad-typescript`](ecuador-cedula-de-identidad-typescript/) | [README](ecuador-cedula-de-identidad-typescript/README.md) | [spec](ecuador-cedula-de-identidad-typescript/spec/index.md) |
| Zig | [`ecuador-cedula-de-identidad-zig`](ecuador-cedula-de-identidad-zig/) | [README](ecuador-cedula-de-identidad-zig/README.md) | [spec](ecuador-cedula-de-identidad-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
