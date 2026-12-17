# National Identification Number (NIN) (Uganda)

Validate the **National Identification Number (NIN)** of **Uganda** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Uganda, ISO 3166 code `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
| Example | `CM90123456ABCD` (compact form `CM90123456ABCD`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

**Where to find it:** Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

## Format and validation rules

**Format:** Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

**Rules:** Fourteen characters issued by the National Identification and Registration Authority: two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/uganda-national-identification-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/uganda-national-identification-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/uganda-national-identification-number-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`uganda-national-identification-number-c`](uganda-national-identification-number-c/) | [README](uganda-national-identification-number-c/README.md) | [spec](uganda-national-identification-number-c/spec/index.md) |
| C++ | [`uganda-national-identification-number-cpp`](uganda-national-identification-number-cpp/) | [README](uganda-national-identification-number-cpp/README.md) | [spec](uganda-national-identification-number-cpp/spec/index.md) |
| C# | [`uganda-national-identification-number-csharp`](uganda-national-identification-number-csharp/) | [README](uganda-national-identification-number-csharp/README.md) | [spec](uganda-national-identification-number-csharp/spec/index.md) |
| Elixir | [`uganda-national-identification-number-elixir`](uganda-national-identification-number-elixir/) | [README](uganda-national-identification-number-elixir/README.md) | [spec](uganda-national-identification-number-elixir/spec/index.md) |
| Go | [`uganda-national-identification-number-go`](uganda-national-identification-number-go/) | [README](uganda-national-identification-number-go/README.md) | [spec](uganda-national-identification-number-go/spec/index.md) |
| Java | [`uganda-national-identification-number-java`](uganda-national-identification-number-java/) | [README](uganda-national-identification-number-java/README.md) | [spec](uganda-national-identification-number-java/spec/index.md) |
| JavaScript | [`uganda-national-identification-number-javascript`](uganda-national-identification-number-javascript/) | [README](uganda-national-identification-number-javascript/README.md) | [spec](uganda-national-identification-number-javascript/spec/index.md) |
| Kotlin | [`uganda-national-identification-number-kotlin`](uganda-national-identification-number-kotlin/) | [README](uganda-national-identification-number-kotlin/README.md) | [spec](uganda-national-identification-number-kotlin/spec/index.md) |
| PHP | [`uganda-national-identification-number-php`](uganda-national-identification-number-php/) | [README](uganda-national-identification-number-php/README.md) | [spec](uganda-national-identification-number-php/spec/index.md) |
| Python | [`uganda-national-identification-number-python`](uganda-national-identification-number-python/) | [README](uganda-national-identification-number-python/README.md) | [spec](uganda-national-identification-number-python/spec/index.md) |
| Ruby | [`uganda-national-identification-number-ruby`](uganda-national-identification-number-ruby/) | [README](uganda-national-identification-number-ruby/README.md) | [spec](uganda-national-identification-number-ruby/spec/index.md) |
| Rust | [`uganda-national-identification-number-rust`](uganda-national-identification-number-rust/) | [README](uganda-national-identification-number-rust/README.md) | [spec](uganda-national-identification-number-rust/spec/index.md) |
| Swift | [`uganda-national-identification-number-swift`](uganda-national-identification-number-swift/) | [README](uganda-national-identification-number-swift/README.md) | [spec](uganda-national-identification-number-swift/spec/index.md) |
| TypeScript | [`uganda-national-identification-number-typescript`](uganda-national-identification-number-typescript/) | [README](uganda-national-identification-number-typescript/README.md) | [spec](uganda-national-identification-number-typescript/spec/index.md) |
| Zig | [`uganda-national-identification-number-zig`](uganda-national-identification-number-zig/) | [README](uganda-national-identification-number-zig/README.md) | [spec](uganda-national-identification-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
