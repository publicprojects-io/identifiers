# Turkish Republic Identity Number (Turkey)

Validate the **Turkish Republic Identity Number** of **Turkey** — T.C. Kimlik Numarası (Türkiye) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Turkey (Türkiye), ISO 3166 code `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Example | `10000000146` (compact form `10000000146`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

## Format and validation rules

**Format:** Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Rules:** Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/turkiye-tc-kimlik-numarasi-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/turkiye-tc-kimlik-numarasi-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/turkiye-tc-kimlik-numarasi-with-specifications/test-vectors.json)
- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`turkiye-tc-kimlik-numarasi-c`](turkiye-tc-kimlik-numarasi-c/) | [README](turkiye-tc-kimlik-numarasi-c/README.md) | [spec](turkiye-tc-kimlik-numarasi-c/spec/index.md) |
| C++ | [`turkiye-tc-kimlik-numarasi-cpp`](turkiye-tc-kimlik-numarasi-cpp/) | [README](turkiye-tc-kimlik-numarasi-cpp/README.md) | [spec](turkiye-tc-kimlik-numarasi-cpp/spec/index.md) |
| C# | [`turkiye-tc-kimlik-numarasi-csharp`](turkiye-tc-kimlik-numarasi-csharp/) | [README](turkiye-tc-kimlik-numarasi-csharp/README.md) | [spec](turkiye-tc-kimlik-numarasi-csharp/spec/index.md) |
| Elixir | [`turkiye-tc-kimlik-numarasi-elixir`](turkiye-tc-kimlik-numarasi-elixir/) | [README](turkiye-tc-kimlik-numarasi-elixir/README.md) | [spec](turkiye-tc-kimlik-numarasi-elixir/spec/index.md) |
| Go | [`turkiye-tc-kimlik-numarasi-go`](turkiye-tc-kimlik-numarasi-go/) | [README](turkiye-tc-kimlik-numarasi-go/README.md) | [spec](turkiye-tc-kimlik-numarasi-go/spec/index.md) |
| Java | [`turkiye-tc-kimlik-numarasi-java`](turkiye-tc-kimlik-numarasi-java/) | [README](turkiye-tc-kimlik-numarasi-java/README.md) | [spec](turkiye-tc-kimlik-numarasi-java/spec/index.md) |
| JavaScript | [`turkiye-tc-kimlik-numarasi-javascript`](turkiye-tc-kimlik-numarasi-javascript/) | [README](turkiye-tc-kimlik-numarasi-javascript/README.md) | [spec](turkiye-tc-kimlik-numarasi-javascript/spec/index.md) |
| Kotlin | [`turkiye-tc-kimlik-numarasi-kotlin`](turkiye-tc-kimlik-numarasi-kotlin/) | [README](turkiye-tc-kimlik-numarasi-kotlin/README.md) | [spec](turkiye-tc-kimlik-numarasi-kotlin/spec/index.md) |
| PHP | [`turkiye-tc-kimlik-numarasi-php`](turkiye-tc-kimlik-numarasi-php/) | [README](turkiye-tc-kimlik-numarasi-php/README.md) | [spec](turkiye-tc-kimlik-numarasi-php/spec/index.md) |
| Python | [`turkiye-tc-kimlik-numarasi-python`](turkiye-tc-kimlik-numarasi-python/) | [README](turkiye-tc-kimlik-numarasi-python/README.md) | [spec](turkiye-tc-kimlik-numarasi-python/spec/index.md) |
| Ruby | [`turkiye-tc-kimlik-numarasi-ruby`](turkiye-tc-kimlik-numarasi-ruby/) | [README](turkiye-tc-kimlik-numarasi-ruby/README.md) | [spec](turkiye-tc-kimlik-numarasi-ruby/spec/index.md) |
| Rust | [`turkiye-tc-kimlik-numarasi-rust`](turkiye-tc-kimlik-numarasi-rust/) | [README](turkiye-tc-kimlik-numarasi-rust/README.md) | [spec](turkiye-tc-kimlik-numarasi-rust/spec/index.md) |
| Swift | [`turkiye-tc-kimlik-numarasi-swift`](turkiye-tc-kimlik-numarasi-swift/) | [README](turkiye-tc-kimlik-numarasi-swift/README.md) | [spec](turkiye-tc-kimlik-numarasi-swift/spec/index.md) |
| TypeScript | [`turkiye-tc-kimlik-numarasi-typescript`](turkiye-tc-kimlik-numarasi-typescript/) | [README](turkiye-tc-kimlik-numarasi-typescript/README.md) | [spec](turkiye-tc-kimlik-numarasi-typescript/spec/index.md) |
| Zig | [`turkiye-tc-kimlik-numarasi-zig`](turkiye-tc-kimlik-numarasi-zig/) | [README](turkiye-tc-kimlik-numarasi-zig/README.md) | [spec](turkiye-tc-kimlik-numarasi-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
