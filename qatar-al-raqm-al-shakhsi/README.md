# Qatar ID Number (QID) (Qatar)

Validate the **Qatar ID Number (QID)** of **Qatar** — الرقم الشخصي (al-Raqm al-Shakhṣī) (قطر (Qaṭar)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Qatar (قطر (Qaṭar)), ISO 3166 code `QA` |
| Identifier | Qatar ID Number (QID) |
| Native name | الرقم الشخصي (al-Raqm al-Shakhṣī) |
| Example | `28563412345` (compact form `28563412345`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

**Where to find it:** Printed on the Qatar ID card for citizens and residents, and shown in the Metrash app.

## Format and validation rules

**Format:** Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

**Rules:** Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/qatar-al-raqm-al-shakhsi-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/qatar-al-raqm-al-shakhsi-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/qatar-al-raqm-al-shakhsi-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`qatar-al-raqm-al-shakhsi-c`](qatar-al-raqm-al-shakhsi-c/) | [README](qatar-al-raqm-al-shakhsi-c/README.md) | [spec](qatar-al-raqm-al-shakhsi-c/spec/index.md) |
| C++ | [`qatar-al-raqm-al-shakhsi-cpp`](qatar-al-raqm-al-shakhsi-cpp/) | [README](qatar-al-raqm-al-shakhsi-cpp/README.md) | [spec](qatar-al-raqm-al-shakhsi-cpp/spec/index.md) |
| C# | [`qatar-al-raqm-al-shakhsi-csharp`](qatar-al-raqm-al-shakhsi-csharp/) | [README](qatar-al-raqm-al-shakhsi-csharp/README.md) | [spec](qatar-al-raqm-al-shakhsi-csharp/spec/index.md) |
| Elixir | [`qatar-al-raqm-al-shakhsi-elixir`](qatar-al-raqm-al-shakhsi-elixir/) | [README](qatar-al-raqm-al-shakhsi-elixir/README.md) | [spec](qatar-al-raqm-al-shakhsi-elixir/spec/index.md) |
| Go | [`qatar-al-raqm-al-shakhsi-go`](qatar-al-raqm-al-shakhsi-go/) | [README](qatar-al-raqm-al-shakhsi-go/README.md) | [spec](qatar-al-raqm-al-shakhsi-go/spec/index.md) |
| Java | [`qatar-al-raqm-al-shakhsi-java`](qatar-al-raqm-al-shakhsi-java/) | [README](qatar-al-raqm-al-shakhsi-java/README.md) | [spec](qatar-al-raqm-al-shakhsi-java/spec/index.md) |
| JavaScript | [`qatar-al-raqm-al-shakhsi-javascript`](qatar-al-raqm-al-shakhsi-javascript/) | [README](qatar-al-raqm-al-shakhsi-javascript/README.md) | [spec](qatar-al-raqm-al-shakhsi-javascript/spec/index.md) |
| Kotlin | [`qatar-al-raqm-al-shakhsi-kotlin`](qatar-al-raqm-al-shakhsi-kotlin/) | [README](qatar-al-raqm-al-shakhsi-kotlin/README.md) | [spec](qatar-al-raqm-al-shakhsi-kotlin/spec/index.md) |
| PHP | [`qatar-al-raqm-al-shakhsi-php`](qatar-al-raqm-al-shakhsi-php/) | [README](qatar-al-raqm-al-shakhsi-php/README.md) | [spec](qatar-al-raqm-al-shakhsi-php/spec/index.md) |
| Python | [`qatar-al-raqm-al-shakhsi-python`](qatar-al-raqm-al-shakhsi-python/) | [README](qatar-al-raqm-al-shakhsi-python/README.md) | [spec](qatar-al-raqm-al-shakhsi-python/spec/index.md) |
| Ruby | [`qatar-al-raqm-al-shakhsi-ruby`](qatar-al-raqm-al-shakhsi-ruby/) | [README](qatar-al-raqm-al-shakhsi-ruby/README.md) | [spec](qatar-al-raqm-al-shakhsi-ruby/spec/index.md) |
| Rust | [`qatar-al-raqm-al-shakhsi-rust`](qatar-al-raqm-al-shakhsi-rust/) | [README](qatar-al-raqm-al-shakhsi-rust/README.md) | [spec](qatar-al-raqm-al-shakhsi-rust/spec/index.md) |
| Swift | [`qatar-al-raqm-al-shakhsi-swift`](qatar-al-raqm-al-shakhsi-swift/) | [README](qatar-al-raqm-al-shakhsi-swift/README.md) | [spec](qatar-al-raqm-al-shakhsi-swift/spec/index.md) |
| TypeScript | [`qatar-al-raqm-al-shakhsi-typescript`](qatar-al-raqm-al-shakhsi-typescript/) | [README](qatar-al-raqm-al-shakhsi-typescript/README.md) | [spec](qatar-al-raqm-al-shakhsi-typescript/spec/index.md) |
| Zig | [`qatar-al-raqm-al-shakhsi-zig`](qatar-al-raqm-al-shakhsi-zig/) | [README](qatar-al-raqm-al-shakhsi-zig/README.md) | [spec](qatar-al-raqm-al-shakhsi-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
