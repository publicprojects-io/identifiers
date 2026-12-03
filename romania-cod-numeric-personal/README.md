# Personal Numerical Code (CNP) (Romania)

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Example | `1800101221144` (compact form `1800101221144`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

## Format and validation rules

**Format:** 13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

**Rules:** Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/romania-cod-numeric-personal-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/romania-cod-numeric-personal-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/romania-cod-numeric-personal-with-specifications/test-vectors.json)
- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`romania-cod-numeric-personal-c`](romania-cod-numeric-personal-c/) | [README](romania-cod-numeric-personal-c/README.md) | [spec](romania-cod-numeric-personal-c/spec/index.md) |
| C++ | [`romania-cod-numeric-personal-cpp`](romania-cod-numeric-personal-cpp/) | [README](romania-cod-numeric-personal-cpp/README.md) | [spec](romania-cod-numeric-personal-cpp/spec/index.md) |
| C# | [`romania-cod-numeric-personal-csharp`](romania-cod-numeric-personal-csharp/) | [README](romania-cod-numeric-personal-csharp/README.md) | [spec](romania-cod-numeric-personal-csharp/spec/index.md) |
| Elixir | [`romania-cod-numeric-personal-elixir`](romania-cod-numeric-personal-elixir/) | [README](romania-cod-numeric-personal-elixir/README.md) | [spec](romania-cod-numeric-personal-elixir/spec/index.md) |
| Go | [`romania-cod-numeric-personal-go`](romania-cod-numeric-personal-go/) | [README](romania-cod-numeric-personal-go/README.md) | [spec](romania-cod-numeric-personal-go/spec/index.md) |
| Java | [`romania-cod-numeric-personal-java`](romania-cod-numeric-personal-java/) | [README](romania-cod-numeric-personal-java/README.md) | [spec](romania-cod-numeric-personal-java/spec/index.md) |
| JavaScript | [`romania-cod-numeric-personal-javascript`](romania-cod-numeric-personal-javascript/) | [README](romania-cod-numeric-personal-javascript/README.md) | [spec](romania-cod-numeric-personal-javascript/spec/index.md) |
| Kotlin | [`romania-cod-numeric-personal-kotlin`](romania-cod-numeric-personal-kotlin/) | [README](romania-cod-numeric-personal-kotlin/README.md) | [spec](romania-cod-numeric-personal-kotlin/spec/index.md) |
| PHP | [`romania-cod-numeric-personal-php`](romania-cod-numeric-personal-php/) | [README](romania-cod-numeric-personal-php/README.md) | [spec](romania-cod-numeric-personal-php/spec/index.md) |
| Python | [`romania-cod-numeric-personal-python`](romania-cod-numeric-personal-python/) | [README](romania-cod-numeric-personal-python/README.md) | [spec](romania-cod-numeric-personal-python/spec/index.md) |
| Ruby | [`romania-cod-numeric-personal-ruby`](romania-cod-numeric-personal-ruby/) | [README](romania-cod-numeric-personal-ruby/README.md) | [spec](romania-cod-numeric-personal-ruby/spec/index.md) |
| Rust | [`romania-cod-numeric-personal-rust`](romania-cod-numeric-personal-rust/) | [README](romania-cod-numeric-personal-rust/README.md) | [spec](romania-cod-numeric-personal-rust/spec/index.md) |
| Swift | [`romania-cod-numeric-personal-swift`](romania-cod-numeric-personal-swift/) | [README](romania-cod-numeric-personal-swift/README.md) | [spec](romania-cod-numeric-personal-swift/spec/index.md) |
| TypeScript | [`romania-cod-numeric-personal-typescript`](romania-cod-numeric-personal-typescript/) | [README](romania-cod-numeric-personal-typescript/README.md) | [spec](romania-cod-numeric-personal-typescript/spec/index.md) |
| Zig | [`romania-cod-numeric-personal-zig`](romania-cod-numeric-personal-zig/) | [README](romania-cod-numeric-personal-zig/README.md) | [spec](romania-cod-numeric-personal-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
