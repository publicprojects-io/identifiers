# Aadhaar (India)

Validate the **Aadhaar** of **India** — आधार (Aadhaar) (भारत (Bhārat)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Aadhaar |
| Native name | आधार (Aadhaar) |
| Example | `2341 2341 2346` (compact form `234123412346`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI); increasingly required to enrol in government health schemes such as Ayushman Bharat.

**Where to find it:** Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through the mAadhaar app and UIDAI's online portal.

## Format and validation rules

**Format:** Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

**Rules:** Twelve digits, the first 2 to 9, the last a Verhoeff check digit.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/bharat-aadhaar-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/bharat-aadhaar-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/bharat-aadhaar-with-specifications/test-vectors.json)
- [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`bharat-aadhaar-c`](bharat-aadhaar-c/) | [README](bharat-aadhaar-c/README.md) | [spec](bharat-aadhaar-c/spec/index.md) |
| C++ | [`bharat-aadhaar-cpp`](bharat-aadhaar-cpp/) | [README](bharat-aadhaar-cpp/README.md) | [spec](bharat-aadhaar-cpp/spec/index.md) |
| C# | [`bharat-aadhaar-csharp`](bharat-aadhaar-csharp/) | [README](bharat-aadhaar-csharp/README.md) | [spec](bharat-aadhaar-csharp/spec/index.md) |
| Elixir | [`bharat-aadhaar-elixir`](bharat-aadhaar-elixir/) | [README](bharat-aadhaar-elixir/README.md) | [spec](bharat-aadhaar-elixir/spec/index.md) |
| Go | [`bharat-aadhaar-go`](bharat-aadhaar-go/) | [README](bharat-aadhaar-go/README.md) | [spec](bharat-aadhaar-go/spec/index.md) |
| Java | [`bharat-aadhaar-java`](bharat-aadhaar-java/) | [README](bharat-aadhaar-java/README.md) | [spec](bharat-aadhaar-java/spec/index.md) |
| JavaScript | [`bharat-aadhaar-javascript`](bharat-aadhaar-javascript/) | [README](bharat-aadhaar-javascript/README.md) | [spec](bharat-aadhaar-javascript/spec/index.md) |
| Kotlin | [`bharat-aadhaar-kotlin`](bharat-aadhaar-kotlin/) | [README](bharat-aadhaar-kotlin/README.md) | [spec](bharat-aadhaar-kotlin/spec/index.md) |
| PHP | [`bharat-aadhaar-php`](bharat-aadhaar-php/) | [README](bharat-aadhaar-php/README.md) | [spec](bharat-aadhaar-php/spec/index.md) |
| Python | [`bharat-aadhaar-python`](bharat-aadhaar-python/) | [README](bharat-aadhaar-python/README.md) | [spec](bharat-aadhaar-python/spec/index.md) |
| Ruby | [`bharat-aadhaar-ruby`](bharat-aadhaar-ruby/) | [README](bharat-aadhaar-ruby/README.md) | [spec](bharat-aadhaar-ruby/spec/index.md) |
| Rust | [`bharat-aadhaar-rust`](bharat-aadhaar-rust/) | [README](bharat-aadhaar-rust/README.md) | [spec](bharat-aadhaar-rust/spec/index.md) |
| Swift | [`bharat-aadhaar-swift`](bharat-aadhaar-swift/) | [README](bharat-aadhaar-swift/README.md) | [spec](bharat-aadhaar-swift/spec/index.md) |
| TypeScript | [`bharat-aadhaar-typescript`](bharat-aadhaar-typescript/) | [README](bharat-aadhaar-typescript/README.md) | [spec](bharat-aadhaar-typescript/spec/index.md) |
| Zig | [`bharat-aadhaar-zig`](bharat-aadhaar-zig/) | [README](bharat-aadhaar-zig/README.md) | [spec](bharat-aadhaar-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
