# National Passport Number (Slovakia)

Validate the **National Passport Number** of **Slovakia** — Cestovný pas (Slovensko) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
| Example | `AB1234567` (compact form `AB1234567`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

**Where to find it:** Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

## Format and validation rules

**Format:** 9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

**Rules:** Two upper-case letters followed by seven digits. No check digit is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/slovensko-pas-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/slovensko-pas-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/slovensko-pas-with-specifications/test-vectors.json)
- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`slovensko-pas-c`](slovensko-pas-c/) | [README](slovensko-pas-c/README.md) | [spec](slovensko-pas-c/spec/index.md) |
| C++ | [`slovensko-pas-cpp`](slovensko-pas-cpp/) | [README](slovensko-pas-cpp/README.md) | [spec](slovensko-pas-cpp/spec/index.md) |
| C# | [`slovensko-pas-csharp`](slovensko-pas-csharp/) | [README](slovensko-pas-csharp/README.md) | [spec](slovensko-pas-csharp/spec/index.md) |
| Elixir | [`slovensko-pas-elixir`](slovensko-pas-elixir/) | [README](slovensko-pas-elixir/README.md) | [spec](slovensko-pas-elixir/spec/index.md) |
| Go | [`slovensko-pas-go`](slovensko-pas-go/) | [README](slovensko-pas-go/README.md) | [spec](slovensko-pas-go/spec/index.md) |
| Java | [`slovensko-pas-java`](slovensko-pas-java/) | [README](slovensko-pas-java/README.md) | [spec](slovensko-pas-java/spec/index.md) |
| JavaScript | [`slovensko-pas-javascript`](slovensko-pas-javascript/) | [README](slovensko-pas-javascript/README.md) | [spec](slovensko-pas-javascript/spec/index.md) |
| Kotlin | [`slovensko-pas-kotlin`](slovensko-pas-kotlin/) | [README](slovensko-pas-kotlin/README.md) | [spec](slovensko-pas-kotlin/spec/index.md) |
| PHP | [`slovensko-pas-php`](slovensko-pas-php/) | [README](slovensko-pas-php/README.md) | [spec](slovensko-pas-php/spec/index.md) |
| Python | [`slovensko-pas-python`](slovensko-pas-python/) | [README](slovensko-pas-python/README.md) | [spec](slovensko-pas-python/spec/index.md) |
| Ruby | [`slovensko-pas-ruby`](slovensko-pas-ruby/) | [README](slovensko-pas-ruby/README.md) | [spec](slovensko-pas-ruby/spec/index.md) |
| Rust | [`slovensko-pas-rust`](slovensko-pas-rust/) | [README](slovensko-pas-rust/README.md) | [spec](slovensko-pas-rust/spec/index.md) |
| Swift | [`slovensko-pas-swift`](slovensko-pas-swift/) | [README](slovensko-pas-swift/README.md) | [spec](slovensko-pas-swift/spec/index.md) |
| TypeScript | [`slovensko-pas-typescript`](slovensko-pas-typescript/) | [README](slovensko-pas-typescript/README.md) | [spec](slovensko-pas-typescript/spec/index.md) |
| Zig | [`slovensko-pas-zig`](slovensko-pas-zig/) | [README](slovensko-pas-zig/README.md) | [spec](slovensko-pas-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
