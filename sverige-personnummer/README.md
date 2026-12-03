# Personal Identity Number (Sweden)

Validate the **Personal Identity Number** of **Sweden** — Personnummer (Sverige) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Sweden (Sverige), ISO 3166 code `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Example | `811218-9876` (compact form `8112189876`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

**Where to find it:** Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

## Format and validation rules

**Format:** 12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

**Rules:** Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/sverige-personnummer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/sverige-personnummer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/sverige-personnummer-with-specifications/test-vectors.json)
- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`sverige-personnummer-c`](sverige-personnummer-c/) | [README](sverige-personnummer-c/README.md) | [spec](sverige-personnummer-c/spec/index.md) |
| C++ | [`sverige-personnummer-cpp`](sverige-personnummer-cpp/) | [README](sverige-personnummer-cpp/README.md) | [spec](sverige-personnummer-cpp/spec/index.md) |
| C# | [`sverige-personnummer-csharp`](sverige-personnummer-csharp/) | [README](sverige-personnummer-csharp/README.md) | [spec](sverige-personnummer-csharp/spec/index.md) |
| Elixir | [`sverige-personnummer-elixir`](sverige-personnummer-elixir/) | [README](sverige-personnummer-elixir/README.md) | [spec](sverige-personnummer-elixir/spec/index.md) |
| Go | [`sverige-personnummer-go`](sverige-personnummer-go/) | [README](sverige-personnummer-go/README.md) | [spec](sverige-personnummer-go/spec/index.md) |
| Java | [`sverige-personnummer-java`](sverige-personnummer-java/) | [README](sverige-personnummer-java/README.md) | [spec](sverige-personnummer-java/spec/index.md) |
| JavaScript | [`sverige-personnummer-javascript`](sverige-personnummer-javascript/) | [README](sverige-personnummer-javascript/README.md) | [spec](sverige-personnummer-javascript/spec/index.md) |
| Kotlin | [`sverige-personnummer-kotlin`](sverige-personnummer-kotlin/) | [README](sverige-personnummer-kotlin/README.md) | [spec](sverige-personnummer-kotlin/spec/index.md) |
| PHP | [`sverige-personnummer-php`](sverige-personnummer-php/) | [README](sverige-personnummer-php/README.md) | [spec](sverige-personnummer-php/spec/index.md) |
| Python | [`sverige-personnummer-python`](sverige-personnummer-python/) | [README](sverige-personnummer-python/README.md) | [spec](sverige-personnummer-python/spec/index.md) |
| Ruby | [`sverige-personnummer-ruby`](sverige-personnummer-ruby/) | [README](sverige-personnummer-ruby/README.md) | [spec](sverige-personnummer-ruby/spec/index.md) |
| Rust | [`sverige-personnummer-rust`](sverige-personnummer-rust/) | [README](sverige-personnummer-rust/README.md) | [spec](sverige-personnummer-rust/spec/index.md) |
| Swift | [`sverige-personnummer-swift`](sverige-personnummer-swift/) | [README](sverige-personnummer-swift/README.md) | [spec](sverige-personnummer-swift/spec/index.md) |
| TypeScript | [`sverige-personnummer-typescript`](sverige-personnummer-typescript/) | [README](sverige-personnummer-typescript/README.md) | [spec](sverige-personnummer-typescript/spec/index.md) |
| Zig | [`sverige-personnummer-zig`](sverige-personnummer-zig/) | [README](sverige-personnummer-zig/README.md) | [spec](sverige-personnummer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
