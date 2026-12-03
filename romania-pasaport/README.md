# National Passport Number (Romania)

Validate the **National Passport Number** of **Romania** — Paşaport (România) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | National Passport Number |
| Native name | Paşaport |
| Example | `AB123456` (compact form `AB123456`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Eight characters: positions 1 and 2 are letters [A-Z] and positions 3–8 are digits [0-9].

**Where to find it:** Romanian passport (Paşaport), printed on the data page.

## Format and validation rules

**Format:** 8 characters: positions 1-2 [A-Z] and positions 3-8 [0-9].

**Rules:** Two upper-case letters followed by six digits. No check digit is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/romania-pasaport-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/romania-pasaport-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/romania-pasaport-with-specifications/test-vectors.json)
- [Romanian passport](https://en.wikipedia.org/wiki/Romanian_passport)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`romania-pasaport-c`](romania-pasaport-c/) | [README](romania-pasaport-c/README.md) | [spec](romania-pasaport-c/spec/index.md) |
| C++ | [`romania-pasaport-cpp`](romania-pasaport-cpp/) | [README](romania-pasaport-cpp/README.md) | [spec](romania-pasaport-cpp/spec/index.md) |
| C# | [`romania-pasaport-csharp`](romania-pasaport-csharp/) | [README](romania-pasaport-csharp/README.md) | [spec](romania-pasaport-csharp/spec/index.md) |
| Elixir | [`romania-pasaport-elixir`](romania-pasaport-elixir/) | [README](romania-pasaport-elixir/README.md) | [spec](romania-pasaport-elixir/spec/index.md) |
| Go | [`romania-pasaport-go`](romania-pasaport-go/) | [README](romania-pasaport-go/README.md) | [spec](romania-pasaport-go/spec/index.md) |
| Java | [`romania-pasaport-java`](romania-pasaport-java/) | [README](romania-pasaport-java/README.md) | [spec](romania-pasaport-java/spec/index.md) |
| JavaScript | [`romania-pasaport-javascript`](romania-pasaport-javascript/) | [README](romania-pasaport-javascript/README.md) | [spec](romania-pasaport-javascript/spec/index.md) |
| Kotlin | [`romania-pasaport-kotlin`](romania-pasaport-kotlin/) | [README](romania-pasaport-kotlin/README.md) | [spec](romania-pasaport-kotlin/spec/index.md) |
| PHP | [`romania-pasaport-php`](romania-pasaport-php/) | [README](romania-pasaport-php/README.md) | [spec](romania-pasaport-php/spec/index.md) |
| Python | [`romania-pasaport-python`](romania-pasaport-python/) | [README](romania-pasaport-python/README.md) | [spec](romania-pasaport-python/spec/index.md) |
| Ruby | [`romania-pasaport-ruby`](romania-pasaport-ruby/) | [README](romania-pasaport-ruby/README.md) | [spec](romania-pasaport-ruby/spec/index.md) |
| Rust | [`romania-pasaport-rust`](romania-pasaport-rust/) | [README](romania-pasaport-rust/README.md) | [spec](romania-pasaport-rust/spec/index.md) |
| Swift | [`romania-pasaport-swift`](romania-pasaport-swift/) | [README](romania-pasaport-swift/README.md) | [spec](romania-pasaport-swift/spec/index.md) |
| TypeScript | [`romania-pasaport-typescript`](romania-pasaport-typescript/) | [README](romania-pasaport-typescript/README.md) | [spec](romania-pasaport-typescript/spec/index.md) |
| Zig | [`romania-pasaport-zig`](romania-pasaport-zig/) | [README](romania-pasaport-zig/README.md) | [spec](romania-pasaport-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
