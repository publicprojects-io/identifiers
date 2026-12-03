# National Passport Number (Malta)

Validate the **National Passport Number** of **Malta** — Numru tal-Passaport (Malta) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Malta, ISO 3166 code `MT` |
| Identifier | National Passport Number |
| Native name | Numru tal-Passaport |
| Example | `1234567` (compact form `1234567`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Seven numerical digits, issued by Identity Malta (formerly the Civil Registration Directorate).

**Where to find it:** Maltese passport (Passaport) issued by Identity Malta.

## Format and validation rules

**Format:** 7 numerical digits issued by the Civil Registration Directorate.

**Rules:** Seven digits, issued by the Civil Registration Directorate. No check digit is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/malta-passport-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/malta-passport-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/malta-passport-number-with-specifications/test-vectors.json)
- [Maltese passport](https://en.wikipedia.org/wiki/Maltese_passport)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`malta-passport-number-c`](malta-passport-number-c/) | [README](malta-passport-number-c/README.md) | [spec](malta-passport-number-c/spec/index.md) |
| C++ | [`malta-passport-number-cpp`](malta-passport-number-cpp/) | [README](malta-passport-number-cpp/README.md) | [spec](malta-passport-number-cpp/spec/index.md) |
| C# | [`malta-passport-number-csharp`](malta-passport-number-csharp/) | [README](malta-passport-number-csharp/README.md) | [spec](malta-passport-number-csharp/spec/index.md) |
| Elixir | [`malta-passport-number-elixir`](malta-passport-number-elixir/) | [README](malta-passport-number-elixir/README.md) | [spec](malta-passport-number-elixir/spec/index.md) |
| Go | [`malta-passport-number-go`](malta-passport-number-go/) | [README](malta-passport-number-go/README.md) | [spec](malta-passport-number-go/spec/index.md) |
| Java | [`malta-passport-number-java`](malta-passport-number-java/) | [README](malta-passport-number-java/README.md) | [spec](malta-passport-number-java/spec/index.md) |
| JavaScript | [`malta-passport-number-javascript`](malta-passport-number-javascript/) | [README](malta-passport-number-javascript/README.md) | [spec](malta-passport-number-javascript/spec/index.md) |
| Kotlin | [`malta-passport-number-kotlin`](malta-passport-number-kotlin/) | [README](malta-passport-number-kotlin/README.md) | [spec](malta-passport-number-kotlin/spec/index.md) |
| PHP | [`malta-passport-number-php`](malta-passport-number-php/) | [README](malta-passport-number-php/README.md) | [spec](malta-passport-number-php/spec/index.md) |
| Python | [`malta-passport-number-python`](malta-passport-number-python/) | [README](malta-passport-number-python/README.md) | [spec](malta-passport-number-python/spec/index.md) |
| Ruby | [`malta-passport-number-ruby`](malta-passport-number-ruby/) | [README](malta-passport-number-ruby/README.md) | [spec](malta-passport-number-ruby/spec/index.md) |
| Rust | [`malta-passport-number-rust`](malta-passport-number-rust/) | [README](malta-passport-number-rust/README.md) | [spec](malta-passport-number-rust/spec/index.md) |
| Swift | [`malta-passport-number-swift`](malta-passport-number-swift/) | [README](malta-passport-number-swift/README.md) | [spec](malta-passport-number-swift/spec/index.md) |
| TypeScript | [`malta-passport-number-typescript`](malta-passport-number-typescript/) | [README](malta-passport-number-typescript/README.md) | [spec](malta-passport-number-typescript/spec/index.md) |
| Zig | [`malta-passport-number-zig`](malta-passport-number-zig/) | [README](malta-passport-number-zig/README.md) | [spec](malta-passport-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
