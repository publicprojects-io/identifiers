# Birth Number / National Identification Number (Czech Republic)

Validate the **Birth Number / National Identification Number** of **Czech Republic** — Rodné číslo (RČ) (Česko) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
| Example | `736028/5163` (compact form `7360285163`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

**Where to find it:** Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

## Format and validation rules

**Format:** nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

**Rules:** YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/cesko-rodne-cislo-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/cesko-rodne-cislo-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/cesko-rodne-cislo-with-specifications/test-vectors.json)
- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`cesko-rodne-cislo-c`](cesko-rodne-cislo-c/) | [README](cesko-rodne-cislo-c/README.md) | [spec](cesko-rodne-cislo-c/spec/index.md) |
| C++ | [`cesko-rodne-cislo-cpp`](cesko-rodne-cislo-cpp/) | [README](cesko-rodne-cislo-cpp/README.md) | [spec](cesko-rodne-cislo-cpp/spec/index.md) |
| C# | [`cesko-rodne-cislo-csharp`](cesko-rodne-cislo-csharp/) | [README](cesko-rodne-cislo-csharp/README.md) | [spec](cesko-rodne-cislo-csharp/spec/index.md) |
| Elixir | [`cesko-rodne-cislo-elixir`](cesko-rodne-cislo-elixir/) | [README](cesko-rodne-cislo-elixir/README.md) | [spec](cesko-rodne-cislo-elixir/spec/index.md) |
| Go | [`cesko-rodne-cislo-go`](cesko-rodne-cislo-go/) | [README](cesko-rodne-cislo-go/README.md) | [spec](cesko-rodne-cislo-go/spec/index.md) |
| Java | [`cesko-rodne-cislo-java`](cesko-rodne-cislo-java/) | [README](cesko-rodne-cislo-java/README.md) | [spec](cesko-rodne-cislo-java/spec/index.md) |
| JavaScript | [`cesko-rodne-cislo-javascript`](cesko-rodne-cislo-javascript/) | [README](cesko-rodne-cislo-javascript/README.md) | [spec](cesko-rodne-cislo-javascript/spec/index.md) |
| Kotlin | [`cesko-rodne-cislo-kotlin`](cesko-rodne-cislo-kotlin/) | [README](cesko-rodne-cislo-kotlin/README.md) | [spec](cesko-rodne-cislo-kotlin/spec/index.md) |
| PHP | [`cesko-rodne-cislo-php`](cesko-rodne-cislo-php/) | [README](cesko-rodne-cislo-php/README.md) | [spec](cesko-rodne-cislo-php/spec/index.md) |
| Python | [`cesko-rodne-cislo-python`](cesko-rodne-cislo-python/) | [README](cesko-rodne-cislo-python/README.md) | [spec](cesko-rodne-cislo-python/spec/index.md) |
| Ruby | [`cesko-rodne-cislo-ruby`](cesko-rodne-cislo-ruby/) | [README](cesko-rodne-cislo-ruby/README.md) | [spec](cesko-rodne-cislo-ruby/spec/index.md) |
| Rust | [`cesko-rodne-cislo-rust`](cesko-rodne-cislo-rust/) | [README](cesko-rodne-cislo-rust/README.md) | [spec](cesko-rodne-cislo-rust/spec/index.md) |
| Swift | [`cesko-rodne-cislo-swift`](cesko-rodne-cislo-swift/) | [README](cesko-rodne-cislo-swift/README.md) | [spec](cesko-rodne-cislo-swift/spec/index.md) |
| TypeScript | [`cesko-rodne-cislo-typescript`](cesko-rodne-cislo-typescript/) | [README](cesko-rodne-cislo-typescript/README.md) | [spec](cesko-rodne-cislo-typescript/spec/index.md) |
| Zig | [`cesko-rodne-cislo-zig`](cesko-rodne-cislo-zig/) | [README](cesko-rodne-cislo-zig/README.md) | [spec](cesko-rodne-cislo-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
