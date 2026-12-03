# Unique Master Citizen Number (EMŠO) (Slovenia)

Validate the **Unique Master Citizen Number (EMŠO)** of **Slovenia** — Enotna Matična Številka Občana (EMŠO) (Slovenija) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Slovenia (Slovenija), ISO 3166 code `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
| Example | `0101006500006` (compact form `0101006500006`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

**Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

## Format and validation rules

**Format:** 13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

**Rules:** Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/slovenija-emso-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/slovenija-emso-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/slovenija-emso-with-specifications/test-vectors.json)
- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`slovenija-emso-c`](slovenija-emso-c/) | [README](slovenija-emso-c/README.md) | [spec](slovenija-emso-c/spec/index.md) |
| C++ | [`slovenija-emso-cpp`](slovenija-emso-cpp/) | [README](slovenija-emso-cpp/README.md) | [spec](slovenija-emso-cpp/spec/index.md) |
| C# | [`slovenija-emso-csharp`](slovenija-emso-csharp/) | [README](slovenija-emso-csharp/README.md) | [spec](slovenija-emso-csharp/spec/index.md) |
| Elixir | [`slovenija-emso-elixir`](slovenija-emso-elixir/) | [README](slovenija-emso-elixir/README.md) | [spec](slovenija-emso-elixir/spec/index.md) |
| Go | [`slovenija-emso-go`](slovenija-emso-go/) | [README](slovenija-emso-go/README.md) | [spec](slovenija-emso-go/spec/index.md) |
| Java | [`slovenija-emso-java`](slovenija-emso-java/) | [README](slovenija-emso-java/README.md) | [spec](slovenija-emso-java/spec/index.md) |
| JavaScript | [`slovenija-emso-javascript`](slovenija-emso-javascript/) | [README](slovenija-emso-javascript/README.md) | [spec](slovenija-emso-javascript/spec/index.md) |
| Kotlin | [`slovenija-emso-kotlin`](slovenija-emso-kotlin/) | [README](slovenija-emso-kotlin/README.md) | [spec](slovenija-emso-kotlin/spec/index.md) |
| PHP | [`slovenija-emso-php`](slovenija-emso-php/) | [README](slovenija-emso-php/README.md) | [spec](slovenija-emso-php/spec/index.md) |
| Python | [`slovenija-emso-python`](slovenija-emso-python/) | [README](slovenija-emso-python/README.md) | [spec](slovenija-emso-python/spec/index.md) |
| Ruby | [`slovenija-emso-ruby`](slovenija-emso-ruby/) | [README](slovenija-emso-ruby/README.md) | [spec](slovenija-emso-ruby/spec/index.md) |
| Rust | [`slovenija-emso-rust`](slovenija-emso-rust/) | [README](slovenija-emso-rust/README.md) | [spec](slovenija-emso-rust/spec/index.md) |
| Swift | [`slovenija-emso-swift`](slovenija-emso-swift/) | [README](slovenija-emso-swift/README.md) | [spec](slovenija-emso-swift/spec/index.md) |
| TypeScript | [`slovenija-emso-typescript`](slovenija-emso-typescript/) | [README](slovenija-emso-typescript/README.md) | [spec](slovenija-emso-typescript/spec/index.md) |
| Zig | [`slovenija-emso-zig`](slovenija-emso-zig/) | [README](slovenija-emso-zig/README.md) | [spec](slovenija-emso-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
