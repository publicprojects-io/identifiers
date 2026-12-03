# National Identity Card Number (Liechtenstein)

Validate the **National Identity Card Number** of **Liechtenstein** — Identitätskarten-Nummer (Liechtenstein) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Liechtenstein, ISO 3166 code `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
| Example | `ID022143586` (compact form `ID022143586`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

**Where to find it:** Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

## Format and validation rules

**Format:** 2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

**Rules:** Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/liechtenstein-national-identity-card-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/liechtenstein-national-identity-card-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/liechtenstein-national-identity-card-number-with-specifications/test-vectors.json)
- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`liechtenstein-national-identity-card-number-c`](liechtenstein-national-identity-card-number-c/) | [README](liechtenstein-national-identity-card-number-c/README.md) | [spec](liechtenstein-national-identity-card-number-c/spec/index.md) |
| C++ | [`liechtenstein-national-identity-card-number-cpp`](liechtenstein-national-identity-card-number-cpp/) | [README](liechtenstein-national-identity-card-number-cpp/README.md) | [spec](liechtenstein-national-identity-card-number-cpp/spec/index.md) |
| C# | [`liechtenstein-national-identity-card-number-csharp`](liechtenstein-national-identity-card-number-csharp/) | [README](liechtenstein-national-identity-card-number-csharp/README.md) | [spec](liechtenstein-national-identity-card-number-csharp/spec/index.md) |
| Elixir | [`liechtenstein-national-identity-card-number-elixir`](liechtenstein-national-identity-card-number-elixir/) | [README](liechtenstein-national-identity-card-number-elixir/README.md) | [spec](liechtenstein-national-identity-card-number-elixir/spec/index.md) |
| Go | [`liechtenstein-national-identity-card-number-go`](liechtenstein-national-identity-card-number-go/) | [README](liechtenstein-national-identity-card-number-go/README.md) | [spec](liechtenstein-national-identity-card-number-go/spec/index.md) |
| Java | [`liechtenstein-national-identity-card-number-java`](liechtenstein-national-identity-card-number-java/) | [README](liechtenstein-national-identity-card-number-java/README.md) | [spec](liechtenstein-national-identity-card-number-java/spec/index.md) |
| JavaScript | [`liechtenstein-national-identity-card-number-javascript`](liechtenstein-national-identity-card-number-javascript/) | [README](liechtenstein-national-identity-card-number-javascript/README.md) | [spec](liechtenstein-national-identity-card-number-javascript/spec/index.md) |
| Kotlin | [`liechtenstein-national-identity-card-number-kotlin`](liechtenstein-national-identity-card-number-kotlin/) | [README](liechtenstein-national-identity-card-number-kotlin/README.md) | [spec](liechtenstein-national-identity-card-number-kotlin/spec/index.md) |
| PHP | [`liechtenstein-national-identity-card-number-php`](liechtenstein-national-identity-card-number-php/) | [README](liechtenstein-national-identity-card-number-php/README.md) | [spec](liechtenstein-national-identity-card-number-php/spec/index.md) |
| Python | [`liechtenstein-national-identity-card-number-python`](liechtenstein-national-identity-card-number-python/) | [README](liechtenstein-national-identity-card-number-python/README.md) | [spec](liechtenstein-national-identity-card-number-python/spec/index.md) |
| Ruby | [`liechtenstein-national-identity-card-number-ruby`](liechtenstein-national-identity-card-number-ruby/) | [README](liechtenstein-national-identity-card-number-ruby/README.md) | [spec](liechtenstein-national-identity-card-number-ruby/spec/index.md) |
| Rust | [`liechtenstein-national-identity-card-number-rust`](liechtenstein-national-identity-card-number-rust/) | [README](liechtenstein-national-identity-card-number-rust/README.md) | [spec](liechtenstein-national-identity-card-number-rust/spec/index.md) |
| Swift | [`liechtenstein-national-identity-card-number-swift`](liechtenstein-national-identity-card-number-swift/) | [README](liechtenstein-national-identity-card-number-swift/README.md) | [spec](liechtenstein-national-identity-card-number-swift/spec/index.md) |
| TypeScript | [`liechtenstein-national-identity-card-number-typescript`](liechtenstein-national-identity-card-number-typescript/) | [README](liechtenstein-national-identity-card-number-typescript/README.md) | [spec](liechtenstein-national-identity-card-number-typescript/spec/index.md) |
| Zig | [`liechtenstein-national-identity-card-number-zig`](liechtenstein-national-identity-card-number-zig/) | [README](liechtenstein-national-identity-card-number-zig/README.md) | [spec](liechtenstein-national-identity-card-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
