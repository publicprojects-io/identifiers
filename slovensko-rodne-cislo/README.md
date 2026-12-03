# Birth Number / Personal Number (Slovakia)

Validate the **Birth Number / Personal Number** of **Slovakia** — Rodné číslo (RČ) (Slovensko) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | Birth Number / Personal Number |
| Native name | Rodné číslo (RČ) |
| Example | `736028/5163` (compact form `7360285163`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number distinguishing persons born on the same date, and X is a check digit such that the entire number is divisible by 11.

**Where to find it:** Birth certificate (rodný list), national ID card (občiansky preukaz), driving licence, and other personal documents.

## Format and validation rules

**Format:** 10 digits in the form YYMMDDCCCX where MM is 01-12 for males and 51-62 for females; X is a check digit and the whole number is divisible by 11.

**Rules:** YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/slovensko-rodne-cislo-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/slovensko-rodne-cislo-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/slovensko-rodne-cislo-with-specifications/test-vectors.json)
- [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`slovensko-rodne-cislo-c`](slovensko-rodne-cislo-c/) | [README](slovensko-rodne-cislo-c/README.md) | [spec](slovensko-rodne-cislo-c/spec/index.md) |
| C++ | [`slovensko-rodne-cislo-cpp`](slovensko-rodne-cislo-cpp/) | [README](slovensko-rodne-cislo-cpp/README.md) | [spec](slovensko-rodne-cislo-cpp/spec/index.md) |
| C# | [`slovensko-rodne-cislo-csharp`](slovensko-rodne-cislo-csharp/) | [README](slovensko-rodne-cislo-csharp/README.md) | [spec](slovensko-rodne-cislo-csharp/spec/index.md) |
| Elixir | [`slovensko-rodne-cislo-elixir`](slovensko-rodne-cislo-elixir/) | [README](slovensko-rodne-cislo-elixir/README.md) | [spec](slovensko-rodne-cislo-elixir/spec/index.md) |
| Go | [`slovensko-rodne-cislo-go`](slovensko-rodne-cislo-go/) | [README](slovensko-rodne-cislo-go/README.md) | [spec](slovensko-rodne-cislo-go/spec/index.md) |
| Java | [`slovensko-rodne-cislo-java`](slovensko-rodne-cislo-java/) | [README](slovensko-rodne-cislo-java/README.md) | [spec](slovensko-rodne-cislo-java/spec/index.md) |
| JavaScript | [`slovensko-rodne-cislo-javascript`](slovensko-rodne-cislo-javascript/) | [README](slovensko-rodne-cislo-javascript/README.md) | [spec](slovensko-rodne-cislo-javascript/spec/index.md) |
| Kotlin | [`slovensko-rodne-cislo-kotlin`](slovensko-rodne-cislo-kotlin/) | [README](slovensko-rodne-cislo-kotlin/README.md) | [spec](slovensko-rodne-cislo-kotlin/spec/index.md) |
| PHP | [`slovensko-rodne-cislo-php`](slovensko-rodne-cislo-php/) | [README](slovensko-rodne-cislo-php/README.md) | [spec](slovensko-rodne-cislo-php/spec/index.md) |
| Python | [`slovensko-rodne-cislo-python`](slovensko-rodne-cislo-python/) | [README](slovensko-rodne-cislo-python/README.md) | [spec](slovensko-rodne-cislo-python/spec/index.md) |
| Ruby | [`slovensko-rodne-cislo-ruby`](slovensko-rodne-cislo-ruby/) | [README](slovensko-rodne-cislo-ruby/README.md) | [spec](slovensko-rodne-cislo-ruby/spec/index.md) |
| Rust | [`slovensko-rodne-cislo-rust`](slovensko-rodne-cislo-rust/) | [README](slovensko-rodne-cislo-rust/README.md) | [spec](slovensko-rodne-cislo-rust/spec/index.md) |
| Swift | [`slovensko-rodne-cislo-swift`](slovensko-rodne-cislo-swift/) | [README](slovensko-rodne-cislo-swift/README.md) | [spec](slovensko-rodne-cislo-swift/spec/index.md) |
| TypeScript | [`slovensko-rodne-cislo-typescript`](slovensko-rodne-cislo-typescript/) | [README](slovensko-rodne-cislo-typescript/README.md) | [spec](slovensko-rodne-cislo-typescript/spec/index.md) |
| Zig | [`slovensko-rodne-cislo-zig`](slovensko-rodne-cislo-zig/) | [README](slovensko-rodne-cislo-zig/README.md) | [spec](slovensko-rodne-cislo-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
