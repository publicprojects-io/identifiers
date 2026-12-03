# Lithuanian Passport Number (Lithuania)

Validate the **Lithuanian Passport Number** of **Lithuania** — Pasas (Lietuva) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Lithuanian Passport Number |
| Native name | Pasas |
| Example | `12345678` (compact form `12345678`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Eight-digit passport-document number printed on the Lithuanian passport (the same document number form is also used on the national ID card).

**Where to find it:** Lithuanian passport (Pasas) and national ID card issued by the Migration Department.

## Format and validation rules

**Format:** 8-digit passport or identity card number.

**Rules:** Eight digits, for a passport or an identity card. No check digit is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/lietuva-pasas-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/lietuva-pasas-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/lietuva-pasas-with-specifications/test-vectors.json)
- [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`lietuva-pasas-c`](lietuva-pasas-c/) | [README](lietuva-pasas-c/README.md) | [spec](lietuva-pasas-c/spec/index.md) |
| C++ | [`lietuva-pasas-cpp`](lietuva-pasas-cpp/) | [README](lietuva-pasas-cpp/README.md) | [spec](lietuva-pasas-cpp/spec/index.md) |
| C# | [`lietuva-pasas-csharp`](lietuva-pasas-csharp/) | [README](lietuva-pasas-csharp/README.md) | [spec](lietuva-pasas-csharp/spec/index.md) |
| Elixir | [`lietuva-pasas-elixir`](lietuva-pasas-elixir/) | [README](lietuva-pasas-elixir/README.md) | [spec](lietuva-pasas-elixir/spec/index.md) |
| Go | [`lietuva-pasas-go`](lietuva-pasas-go/) | [README](lietuva-pasas-go/README.md) | [spec](lietuva-pasas-go/spec/index.md) |
| Java | [`lietuva-pasas-java`](lietuva-pasas-java/) | [README](lietuva-pasas-java/README.md) | [spec](lietuva-pasas-java/spec/index.md) |
| JavaScript | [`lietuva-pasas-javascript`](lietuva-pasas-javascript/) | [README](lietuva-pasas-javascript/README.md) | [spec](lietuva-pasas-javascript/spec/index.md) |
| Kotlin | [`lietuva-pasas-kotlin`](lietuva-pasas-kotlin/) | [README](lietuva-pasas-kotlin/README.md) | [spec](lietuva-pasas-kotlin/spec/index.md) |
| PHP | [`lietuva-pasas-php`](lietuva-pasas-php/) | [README](lietuva-pasas-php/README.md) | [spec](lietuva-pasas-php/spec/index.md) |
| Python | [`lietuva-pasas-python`](lietuva-pasas-python/) | [README](lietuva-pasas-python/README.md) | [spec](lietuva-pasas-python/spec/index.md) |
| Ruby | [`lietuva-pasas-ruby`](lietuva-pasas-ruby/) | [README](lietuva-pasas-ruby/README.md) | [spec](lietuva-pasas-ruby/spec/index.md) |
| Rust | [`lietuva-pasas-rust`](lietuva-pasas-rust/) | [README](lietuva-pasas-rust/README.md) | [spec](lietuva-pasas-rust/spec/index.md) |
| Swift | [`lietuva-pasas-swift`](lietuva-pasas-swift/) | [README](lietuva-pasas-swift/README.md) | [spec](lietuva-pasas-swift/spec/index.md) |
| TypeScript | [`lietuva-pasas-typescript`](lietuva-pasas-typescript/) | [README](lietuva-pasas-typescript/README.md) | [spec](lietuva-pasas-typescript/spec/index.md) |
| Zig | [`lietuva-pasas-zig`](lietuva-pasas-zig/) | [README](lietuva-pasas-zig/README.md) | [spec](lietuva-pasas-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
