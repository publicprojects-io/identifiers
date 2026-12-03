# National Passport Number (Netherlands)

Validate the **National Passport Number** of **Netherlands** — Paspoortnummer (Nederland) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | National Passport Number |
| Native name | Paspoortnummer |
| Example | `SPECI2014` (compact form `SPECI2014`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Nine characters: positions 1 and 2 are uppercase letters [A-Z] except O; positions 3–8 are alphanumeric [A-Z][0-9] except O; position 9 is a digit [0-9].

**Where to find it:** Dutch passport (Nederlands paspoort), printed on the data page and in the machine-readable zone.

## Format and validation rules

**Format:** 9 characters: positions 1-2 [A-Z] except 'O', positions 3-8 [A-Z 0-9] except 'O', position 9 [0-9].

**Rules:** Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is never used (the digit 0 is). No check digit is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/nederland-paspoort-nummer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/nederland-paspoort-nummer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/nederland-paspoort-nummer-with-specifications/test-vectors.json)
- [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`nederland-paspoort-nummer-c`](nederland-paspoort-nummer-c/) | [README](nederland-paspoort-nummer-c/README.md) | [spec](nederland-paspoort-nummer-c/spec/index.md) |
| C++ | [`nederland-paspoort-nummer-cpp`](nederland-paspoort-nummer-cpp/) | [README](nederland-paspoort-nummer-cpp/README.md) | [spec](nederland-paspoort-nummer-cpp/spec/index.md) |
| C# | [`nederland-paspoort-nummer-csharp`](nederland-paspoort-nummer-csharp/) | [README](nederland-paspoort-nummer-csharp/README.md) | [spec](nederland-paspoort-nummer-csharp/spec/index.md) |
| Elixir | [`nederland-paspoort-nummer-elixir`](nederland-paspoort-nummer-elixir/) | [README](nederland-paspoort-nummer-elixir/README.md) | [spec](nederland-paspoort-nummer-elixir/spec/index.md) |
| Go | [`nederland-paspoort-nummer-go`](nederland-paspoort-nummer-go/) | [README](nederland-paspoort-nummer-go/README.md) | [spec](nederland-paspoort-nummer-go/spec/index.md) |
| Java | [`nederland-paspoort-nummer-java`](nederland-paspoort-nummer-java/) | [README](nederland-paspoort-nummer-java/README.md) | [spec](nederland-paspoort-nummer-java/spec/index.md) |
| JavaScript | [`nederland-paspoort-nummer-javascript`](nederland-paspoort-nummer-javascript/) | [README](nederland-paspoort-nummer-javascript/README.md) | [spec](nederland-paspoort-nummer-javascript/spec/index.md) |
| Kotlin | [`nederland-paspoort-nummer-kotlin`](nederland-paspoort-nummer-kotlin/) | [README](nederland-paspoort-nummer-kotlin/README.md) | [spec](nederland-paspoort-nummer-kotlin/spec/index.md) |
| PHP | [`nederland-paspoort-nummer-php`](nederland-paspoort-nummer-php/) | [README](nederland-paspoort-nummer-php/README.md) | [spec](nederland-paspoort-nummer-php/spec/index.md) |
| Python | [`nederland-paspoort-nummer-python`](nederland-paspoort-nummer-python/) | [README](nederland-paspoort-nummer-python/README.md) | [spec](nederland-paspoort-nummer-python/spec/index.md) |
| Ruby | [`nederland-paspoort-nummer-ruby`](nederland-paspoort-nummer-ruby/) | [README](nederland-paspoort-nummer-ruby/README.md) | [spec](nederland-paspoort-nummer-ruby/spec/index.md) |
| Rust | [`nederland-paspoort-nummer-rust`](nederland-paspoort-nummer-rust/) | [README](nederland-paspoort-nummer-rust/README.md) | [spec](nederland-paspoort-nummer-rust/spec/index.md) |
| Swift | [`nederland-paspoort-nummer-swift`](nederland-paspoort-nummer-swift/) | [README](nederland-paspoort-nummer-swift/README.md) | [spec](nederland-paspoort-nummer-swift/spec/index.md) |
| TypeScript | [`nederland-paspoort-nummer-typescript`](nederland-paspoort-nummer-typescript/) | [README](nederland-paspoort-nummer-typescript/README.md) | [spec](nederland-paspoort-nummer-typescript/spec/index.md) |
| Zig | [`nederland-paspoort-nummer-zig`](nederland-paspoort-nummer-zig/) | [README](nederland-paspoort-nummer-zig/README.md) | [spec](nederland-paspoort-nummer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
