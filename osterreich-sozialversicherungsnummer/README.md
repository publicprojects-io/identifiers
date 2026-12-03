# Social Insurance Number (SVNR) (Austria)

Validate the **Social Insurance Number (SVNR)** of **Austria** — Sozialversicherungsnummer (SVNR) (Österreich) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Austria (Österreich), ISO 3166 code `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Example | `1237 010180` (compact form `1237010180`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

## Format and validation rules

**Format:** Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Rules:** Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/osterreich-sozialversicherungsnummer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/osterreich-sozialversicherungsnummer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/osterreich-sozialversicherungsnummer-with-specifications/test-vectors.json)
- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`osterreich-sozialversicherungsnummer-c`](osterreich-sozialversicherungsnummer-c/) | [README](osterreich-sozialversicherungsnummer-c/README.md) | [spec](osterreich-sozialversicherungsnummer-c/spec/index.md) |
| C++ | [`osterreich-sozialversicherungsnummer-cpp`](osterreich-sozialversicherungsnummer-cpp/) | [README](osterreich-sozialversicherungsnummer-cpp/README.md) | [spec](osterreich-sozialversicherungsnummer-cpp/spec/index.md) |
| C# | [`osterreich-sozialversicherungsnummer-csharp`](osterreich-sozialversicherungsnummer-csharp/) | [README](osterreich-sozialversicherungsnummer-csharp/README.md) | [spec](osterreich-sozialversicherungsnummer-csharp/spec/index.md) |
| Elixir | [`osterreich-sozialversicherungsnummer-elixir`](osterreich-sozialversicherungsnummer-elixir/) | [README](osterreich-sozialversicherungsnummer-elixir/README.md) | [spec](osterreich-sozialversicherungsnummer-elixir/spec/index.md) |
| Go | [`osterreich-sozialversicherungsnummer-go`](osterreich-sozialversicherungsnummer-go/) | [README](osterreich-sozialversicherungsnummer-go/README.md) | [spec](osterreich-sozialversicherungsnummer-go/spec/index.md) |
| Java | [`osterreich-sozialversicherungsnummer-java`](osterreich-sozialversicherungsnummer-java/) | [README](osterreich-sozialversicherungsnummer-java/README.md) | [spec](osterreich-sozialversicherungsnummer-java/spec/index.md) |
| JavaScript | [`osterreich-sozialversicherungsnummer-javascript`](osterreich-sozialversicherungsnummer-javascript/) | [README](osterreich-sozialversicherungsnummer-javascript/README.md) | [spec](osterreich-sozialversicherungsnummer-javascript/spec/index.md) |
| Kotlin | [`osterreich-sozialversicherungsnummer-kotlin`](osterreich-sozialversicherungsnummer-kotlin/) | [README](osterreich-sozialversicherungsnummer-kotlin/README.md) | [spec](osterreich-sozialversicherungsnummer-kotlin/spec/index.md) |
| PHP | [`osterreich-sozialversicherungsnummer-php`](osterreich-sozialversicherungsnummer-php/) | [README](osterreich-sozialversicherungsnummer-php/README.md) | [spec](osterreich-sozialversicherungsnummer-php/spec/index.md) |
| Python | [`osterreich-sozialversicherungsnummer-python`](osterreich-sozialversicherungsnummer-python/) | [README](osterreich-sozialversicherungsnummer-python/README.md) | [spec](osterreich-sozialversicherungsnummer-python/spec/index.md) |
| Ruby | [`osterreich-sozialversicherungsnummer-ruby`](osterreich-sozialversicherungsnummer-ruby/) | [README](osterreich-sozialversicherungsnummer-ruby/README.md) | [spec](osterreich-sozialversicherungsnummer-ruby/spec/index.md) |
| Rust | [`osterreich-sozialversicherungsnummer-rust`](osterreich-sozialversicherungsnummer-rust/) | [README](osterreich-sozialversicherungsnummer-rust/README.md) | [spec](osterreich-sozialversicherungsnummer-rust/spec/index.md) |
| Swift | [`osterreich-sozialversicherungsnummer-swift`](osterreich-sozialversicherungsnummer-swift/) | [README](osterreich-sozialversicherungsnummer-swift/README.md) | [spec](osterreich-sozialversicherungsnummer-swift/spec/index.md) |
| TypeScript | [`osterreich-sozialversicherungsnummer-typescript`](osterreich-sozialversicherungsnummer-typescript/) | [README](osterreich-sozialversicherungsnummer-typescript/README.md) | [spec](osterreich-sozialversicherungsnummer-typescript/spec/index.md) |
| Zig | [`osterreich-sozialversicherungsnummer-zig`](osterreich-sozialversicherungsnummer-zig/) | [README](osterreich-sozialversicherungsnummer-zig/README.md) | [spec](osterreich-sozialversicherungsnummer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
