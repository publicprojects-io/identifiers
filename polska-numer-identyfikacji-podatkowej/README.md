# Tax Identification Number (NIP) (Poland)

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Example | `123-456-32-18` (compact form `1234563218`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

## Format and validation rules

**Format:** 10 numeric digits used for tax identification.

**Rules:** Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/polska-numer-identyfikacji-podatkowej-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/polska-numer-identyfikacji-podatkowej-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/polska-numer-identyfikacji-podatkowej-with-specifications/test-vectors.json)
- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`polska-numer-identyfikacji-podatkowej-c`](polska-numer-identyfikacji-podatkowej-c/) | [README](polska-numer-identyfikacji-podatkowej-c/README.md) | [spec](polska-numer-identyfikacji-podatkowej-c/spec/index.md) |
| C++ | [`polska-numer-identyfikacji-podatkowej-cpp`](polska-numer-identyfikacji-podatkowej-cpp/) | [README](polska-numer-identyfikacji-podatkowej-cpp/README.md) | [spec](polska-numer-identyfikacji-podatkowej-cpp/spec/index.md) |
| C# | [`polska-numer-identyfikacji-podatkowej-csharp`](polska-numer-identyfikacji-podatkowej-csharp/) | [README](polska-numer-identyfikacji-podatkowej-csharp/README.md) | [spec](polska-numer-identyfikacji-podatkowej-csharp/spec/index.md) |
| Elixir | [`polska-numer-identyfikacji-podatkowej-elixir`](polska-numer-identyfikacji-podatkowej-elixir/) | [README](polska-numer-identyfikacji-podatkowej-elixir/README.md) | [spec](polska-numer-identyfikacji-podatkowej-elixir/spec/index.md) |
| Go | [`polska-numer-identyfikacji-podatkowej-go`](polska-numer-identyfikacji-podatkowej-go/) | [README](polska-numer-identyfikacji-podatkowej-go/README.md) | [spec](polska-numer-identyfikacji-podatkowej-go/spec/index.md) |
| Java | [`polska-numer-identyfikacji-podatkowej-java`](polska-numer-identyfikacji-podatkowej-java/) | [README](polska-numer-identyfikacji-podatkowej-java/README.md) | [spec](polska-numer-identyfikacji-podatkowej-java/spec/index.md) |
| JavaScript | [`polska-numer-identyfikacji-podatkowej-javascript`](polska-numer-identyfikacji-podatkowej-javascript/) | [README](polska-numer-identyfikacji-podatkowej-javascript/README.md) | [spec](polska-numer-identyfikacji-podatkowej-javascript/spec/index.md) |
| Kotlin | [`polska-numer-identyfikacji-podatkowej-kotlin`](polska-numer-identyfikacji-podatkowej-kotlin/) | [README](polska-numer-identyfikacji-podatkowej-kotlin/README.md) | [spec](polska-numer-identyfikacji-podatkowej-kotlin/spec/index.md) |
| PHP | [`polska-numer-identyfikacji-podatkowej-php`](polska-numer-identyfikacji-podatkowej-php/) | [README](polska-numer-identyfikacji-podatkowej-php/README.md) | [spec](polska-numer-identyfikacji-podatkowej-php/spec/index.md) |
| Python | [`polska-numer-identyfikacji-podatkowej-python`](polska-numer-identyfikacji-podatkowej-python/) | [README](polska-numer-identyfikacji-podatkowej-python/README.md) | [spec](polska-numer-identyfikacji-podatkowej-python/spec/index.md) |
| Ruby | [`polska-numer-identyfikacji-podatkowej-ruby`](polska-numer-identyfikacji-podatkowej-ruby/) | [README](polska-numer-identyfikacji-podatkowej-ruby/README.md) | [spec](polska-numer-identyfikacji-podatkowej-ruby/spec/index.md) |
| Rust | [`polska-numer-identyfikacji-podatkowej-rust`](polska-numer-identyfikacji-podatkowej-rust/) | [README](polska-numer-identyfikacji-podatkowej-rust/README.md) | [spec](polska-numer-identyfikacji-podatkowej-rust/spec/index.md) |
| Swift | [`polska-numer-identyfikacji-podatkowej-swift`](polska-numer-identyfikacji-podatkowej-swift/) | [README](polska-numer-identyfikacji-podatkowej-swift/README.md) | [spec](polska-numer-identyfikacji-podatkowej-swift/spec/index.md) |
| TypeScript | [`polska-numer-identyfikacji-podatkowej-typescript`](polska-numer-identyfikacji-podatkowej-typescript/) | [README](polska-numer-identyfikacji-podatkowej-typescript/README.md) | [spec](polska-numer-identyfikacji-podatkowej-typescript/spec/index.md) |
| Zig | [`polska-numer-identyfikacji-podatkowej-zig`](polska-numer-identyfikacji-podatkowej-zig/) | [README](polska-numer-identyfikacji-podatkowej-zig/README.md) | [spec](polska-numer-identyfikacji-podatkowej-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
