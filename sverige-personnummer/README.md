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

- [Language-neutral specification](specifications/spec/index.md)
- [Algorithm (pseudocode)](specifications/spec/algorithm.md)
- [Test vectors (JSON)](specifications/test-vectors.json)
- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`implementations/c/`](implementations/c/) | [README](implementations/c/README.md) | [spec](implementations/c/spec/index.md) |
| C++ | [`implementations/cpp/`](implementations/cpp/) | [README](implementations/cpp/README.md) | [spec](implementations/cpp/spec/index.md) |
| C# | [`implementations/csharp/`](implementations/csharp/) | [README](implementations/csharp/README.md) | [spec](implementations/csharp/spec/index.md) |
| Elixir | [`implementations/elixir/`](implementations/elixir/) | [README](implementations/elixir/README.md) | [spec](implementations/elixir/spec/index.md) |
| Go | [`implementations/go/`](implementations/go/) | [README](implementations/go/README.md) | [spec](implementations/go/spec/index.md) |
| Java | [`implementations/java/`](implementations/java/) | [README](implementations/java/README.md) | [spec](implementations/java/spec/index.md) |
| JavaScript | [`implementations/javascript/`](implementations/javascript/) | [README](implementations/javascript/README.md) | [spec](implementations/javascript/spec/index.md) |
| Kotlin | [`implementations/kotlin/`](implementations/kotlin/) | [README](implementations/kotlin/README.md) | [spec](implementations/kotlin/spec/index.md) |
| PHP | [`implementations/php/`](implementations/php/) | [README](implementations/php/README.md) | [spec](implementations/php/spec/index.md) |
| Python | [`implementations/python/`](implementations/python/) | [README](implementations/python/README.md) | [spec](implementations/python/spec/index.md) |
| Ruby | [`implementations/ruby/`](implementations/ruby/) | [README](implementations/ruby/README.md) | [spec](implementations/ruby/spec/index.md) |
| Rust | [`implementations/rust/`](implementations/rust/) | [README](implementations/rust/README.md) | [spec](implementations/rust/spec/index.md) |
| Swift | [`implementations/swift/`](implementations/swift/) | [README](implementations/swift/README.md) | [spec](implementations/swift/spec/index.md) |
| TypeScript | [`implementations/typescript/`](implementations/typescript/) | [README](implementations/typescript/README.md) | [spec](implementations/typescript/spec/index.md) |
| Zig | [`implementations/zig/`](implementations/zig/) | [README](implementations/zig/README.md) | [spec](implementations/zig/spec/index.md) |

## Repository and ownership

This is the repository [`publicprojects-io/sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer),
administered by the `publicprojects-io/sverige-personnummer-maintainers` team. Its hand-written inputs are `identifier.toml` (names,
description, references and worked vectors) and `defs/` (the validator in each language and the
specification's algorithm fragment); everything else is generated from them by the shared
generator in [`publicprojects-io/identifiers`](https://github.com/publicprojects-io/identifiers).
Change the inputs, regenerate, and every package and the specification change together.

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
