# Taxpayer Registration Card Number (RNOKPP) (Ukraine)

Validate the **Taxpayer Registration Card Number (RNOKPP)** of **Ukraine** — Реєстраційний номер облікової картки платника податків (РНОКПП) (Україна (Ukrayina)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Ukraine (Україна (Ukrayina)), ISO 3166 code `UA` |
| Identifier | Taxpayer Registration Card Number (RNOKPP) |
| Native name | Реєстраційний номер облікової картки платника податків (РНОКПП) |
| Example | `3006321856` (compact form `3006321856`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

**Where to find it:** Printed on the Taxpayer Registration Card (Картка платника податків) and required for employment, banking, and Ukraine's mandatory state social (including health) insurance records.

## Format and validation rules

**Format:** Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

**Rules:** Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/ukrayina-rnokpp-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/ukrayina-rnokpp-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/ukrayina-rnokpp-with-specifications/test-vectors.json)
- [Taxpayer Identification Number#Ukraine](https://en.wikipedia.org/wiki/Taxpayer_Identification_Number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`ukrayina-rnokpp-c`](ukrayina-rnokpp-c/) | [README](ukrayina-rnokpp-c/README.md) | [spec](ukrayina-rnokpp-c/spec/index.md) |
| C++ | [`ukrayina-rnokpp-cpp`](ukrayina-rnokpp-cpp/) | [README](ukrayina-rnokpp-cpp/README.md) | [spec](ukrayina-rnokpp-cpp/spec/index.md) |
| C# | [`ukrayina-rnokpp-csharp`](ukrayina-rnokpp-csharp/) | [README](ukrayina-rnokpp-csharp/README.md) | [spec](ukrayina-rnokpp-csharp/spec/index.md) |
| Elixir | [`ukrayina-rnokpp-elixir`](ukrayina-rnokpp-elixir/) | [README](ukrayina-rnokpp-elixir/README.md) | [spec](ukrayina-rnokpp-elixir/spec/index.md) |
| Go | [`ukrayina-rnokpp-go`](ukrayina-rnokpp-go/) | [README](ukrayina-rnokpp-go/README.md) | [spec](ukrayina-rnokpp-go/spec/index.md) |
| Java | [`ukrayina-rnokpp-java`](ukrayina-rnokpp-java/) | [README](ukrayina-rnokpp-java/README.md) | [spec](ukrayina-rnokpp-java/spec/index.md) |
| JavaScript | [`ukrayina-rnokpp-javascript`](ukrayina-rnokpp-javascript/) | [README](ukrayina-rnokpp-javascript/README.md) | [spec](ukrayina-rnokpp-javascript/spec/index.md) |
| Kotlin | [`ukrayina-rnokpp-kotlin`](ukrayina-rnokpp-kotlin/) | [README](ukrayina-rnokpp-kotlin/README.md) | [spec](ukrayina-rnokpp-kotlin/spec/index.md) |
| PHP | [`ukrayina-rnokpp-php`](ukrayina-rnokpp-php/) | [README](ukrayina-rnokpp-php/README.md) | [spec](ukrayina-rnokpp-php/spec/index.md) |
| Python | [`ukrayina-rnokpp-python`](ukrayina-rnokpp-python/) | [README](ukrayina-rnokpp-python/README.md) | [spec](ukrayina-rnokpp-python/spec/index.md) |
| Ruby | [`ukrayina-rnokpp-ruby`](ukrayina-rnokpp-ruby/) | [README](ukrayina-rnokpp-ruby/README.md) | [spec](ukrayina-rnokpp-ruby/spec/index.md) |
| Rust | [`ukrayina-rnokpp-rust`](ukrayina-rnokpp-rust/) | [README](ukrayina-rnokpp-rust/README.md) | [spec](ukrayina-rnokpp-rust/spec/index.md) |
| Swift | [`ukrayina-rnokpp-swift`](ukrayina-rnokpp-swift/) | [README](ukrayina-rnokpp-swift/README.md) | [spec](ukrayina-rnokpp-swift/spec/index.md) |
| TypeScript | [`ukrayina-rnokpp-typescript`](ukrayina-rnokpp-typescript/) | [README](ukrayina-rnokpp-typescript/README.md) | [spec](ukrayina-rnokpp-typescript/spec/index.md) |
| Zig | [`ukrayina-rnokpp-zig`](ukrayina-rnokpp-zig/) | [README](ukrayina-rnokpp-zig/README.md) | [spec](ukrayina-rnokpp-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
