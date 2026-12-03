# Computerized National Identity Card Number (CNIC) (Pakistan)

Validate the **Computerized National Identity Card Number (CNIC)** of **Pakistan** — قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) (پاکستان (Pākistān)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Example | `35202-1234567-1` (compact form `3520212345671`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

## Format and validation rules

**Format:** Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

**Rules:** Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/pakistan-computerized-national-identity-card-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/pakistan-computerized-national-identity-card-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/pakistan-computerized-national-identity-card-with-specifications/test-vectors.json)
- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`pakistan-computerized-national-identity-card-c`](pakistan-computerized-national-identity-card-c/) | [README](pakistan-computerized-national-identity-card-c/README.md) | [spec](pakistan-computerized-national-identity-card-c/spec/index.md) |
| C++ | [`pakistan-computerized-national-identity-card-cpp`](pakistan-computerized-national-identity-card-cpp/) | [README](pakistan-computerized-national-identity-card-cpp/README.md) | [spec](pakistan-computerized-national-identity-card-cpp/spec/index.md) |
| C# | [`pakistan-computerized-national-identity-card-csharp`](pakistan-computerized-national-identity-card-csharp/) | [README](pakistan-computerized-national-identity-card-csharp/README.md) | [spec](pakistan-computerized-national-identity-card-csharp/spec/index.md) |
| Elixir | [`pakistan-computerized-national-identity-card-elixir`](pakistan-computerized-national-identity-card-elixir/) | [README](pakistan-computerized-national-identity-card-elixir/README.md) | [spec](pakistan-computerized-national-identity-card-elixir/spec/index.md) |
| Go | [`pakistan-computerized-national-identity-card-go`](pakistan-computerized-national-identity-card-go/) | [README](pakistan-computerized-national-identity-card-go/README.md) | [spec](pakistan-computerized-national-identity-card-go/spec/index.md) |
| Java | [`pakistan-computerized-national-identity-card-java`](pakistan-computerized-national-identity-card-java/) | [README](pakistan-computerized-national-identity-card-java/README.md) | [spec](pakistan-computerized-national-identity-card-java/spec/index.md) |
| JavaScript | [`pakistan-computerized-national-identity-card-javascript`](pakistan-computerized-national-identity-card-javascript/) | [README](pakistan-computerized-national-identity-card-javascript/README.md) | [spec](pakistan-computerized-national-identity-card-javascript/spec/index.md) |
| Kotlin | [`pakistan-computerized-national-identity-card-kotlin`](pakistan-computerized-national-identity-card-kotlin/) | [README](pakistan-computerized-national-identity-card-kotlin/README.md) | [spec](pakistan-computerized-national-identity-card-kotlin/spec/index.md) |
| PHP | [`pakistan-computerized-national-identity-card-php`](pakistan-computerized-national-identity-card-php/) | [README](pakistan-computerized-national-identity-card-php/README.md) | [spec](pakistan-computerized-national-identity-card-php/spec/index.md) |
| Python | [`pakistan-computerized-national-identity-card-python`](pakistan-computerized-national-identity-card-python/) | [README](pakistan-computerized-national-identity-card-python/README.md) | [spec](pakistan-computerized-national-identity-card-python/spec/index.md) |
| Ruby | [`pakistan-computerized-national-identity-card-ruby`](pakistan-computerized-national-identity-card-ruby/) | [README](pakistan-computerized-national-identity-card-ruby/README.md) | [spec](pakistan-computerized-national-identity-card-ruby/spec/index.md) |
| Rust | [`pakistan-computerized-national-identity-card-rust`](pakistan-computerized-national-identity-card-rust/) | [README](pakistan-computerized-national-identity-card-rust/README.md) | [spec](pakistan-computerized-national-identity-card-rust/spec/index.md) |
| Swift | [`pakistan-computerized-national-identity-card-swift`](pakistan-computerized-national-identity-card-swift/) | [README](pakistan-computerized-national-identity-card-swift/README.md) | [spec](pakistan-computerized-national-identity-card-swift/spec/index.md) |
| TypeScript | [`pakistan-computerized-national-identity-card-typescript`](pakistan-computerized-national-identity-card-typescript/) | [README](pakistan-computerized-national-identity-card-typescript/README.md) | [spec](pakistan-computerized-national-identity-card-typescript/spec/index.md) |
| Zig | [`pakistan-computerized-national-identity-card-zig`](pakistan-computerized-national-identity-card-zig/) | [README](pakistan-computerized-national-identity-card-zig/README.md) | [spec](pakistan-computerized-national-identity-card-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
