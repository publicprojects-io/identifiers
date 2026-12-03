# Personal Code (Latvia)

Validate the **Personal Code** of **Latvia** — Personas kods (Latvija) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Example | `161175-19997` (compact form `16117519997`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

**Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

## Format and validation rules

**Format:** 11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

**Rules:** Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/latvija-personas-kods-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/latvija-personas-kods-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/latvija-personas-kods-with-specifications/test-vectors.json)
- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`latvija-personas-kods-c`](latvija-personas-kods-c/) | [README](latvija-personas-kods-c/README.md) | [spec](latvija-personas-kods-c/spec/index.md) |
| C++ | [`latvija-personas-kods-cpp`](latvija-personas-kods-cpp/) | [README](latvija-personas-kods-cpp/README.md) | [spec](latvija-personas-kods-cpp/spec/index.md) |
| C# | [`latvija-personas-kods-csharp`](latvija-personas-kods-csharp/) | [README](latvija-personas-kods-csharp/README.md) | [spec](latvija-personas-kods-csharp/spec/index.md) |
| Elixir | [`latvija-personas-kods-elixir`](latvija-personas-kods-elixir/) | [README](latvija-personas-kods-elixir/README.md) | [spec](latvija-personas-kods-elixir/spec/index.md) |
| Go | [`latvija-personas-kods-go`](latvija-personas-kods-go/) | [README](latvija-personas-kods-go/README.md) | [spec](latvija-personas-kods-go/spec/index.md) |
| Java | [`latvija-personas-kods-java`](latvija-personas-kods-java/) | [README](latvija-personas-kods-java/README.md) | [spec](latvija-personas-kods-java/spec/index.md) |
| JavaScript | [`latvija-personas-kods-javascript`](latvija-personas-kods-javascript/) | [README](latvija-personas-kods-javascript/README.md) | [spec](latvija-personas-kods-javascript/spec/index.md) |
| Kotlin | [`latvija-personas-kods-kotlin`](latvija-personas-kods-kotlin/) | [README](latvija-personas-kods-kotlin/README.md) | [spec](latvija-personas-kods-kotlin/spec/index.md) |
| PHP | [`latvija-personas-kods-php`](latvija-personas-kods-php/) | [README](latvija-personas-kods-php/README.md) | [spec](latvija-personas-kods-php/spec/index.md) |
| Python | [`latvija-personas-kods-python`](latvija-personas-kods-python/) | [README](latvija-personas-kods-python/README.md) | [spec](latvija-personas-kods-python/spec/index.md) |
| Ruby | [`latvija-personas-kods-ruby`](latvija-personas-kods-ruby/) | [README](latvija-personas-kods-ruby/README.md) | [spec](latvija-personas-kods-ruby/spec/index.md) |
| Rust | [`latvija-personas-kods-rust`](latvija-personas-kods-rust/) | [README](latvija-personas-kods-rust/README.md) | [spec](latvija-personas-kods-rust/spec/index.md) |
| Swift | [`latvija-personas-kods-swift`](latvija-personas-kods-swift/) | [README](latvija-personas-kods-swift/README.md) | [spec](latvija-personas-kods-swift/spec/index.md) |
| TypeScript | [`latvija-personas-kods-typescript`](latvija-personas-kods-typescript/) | [README](latvija-personas-kods-typescript/README.md) | [spec](latvija-personas-kods-typescript/spec/index.md) |
| Zig | [`latvija-personas-kods-zig`](latvija-personas-kods-zig/) | [README](latvija-personas-kods-zig/README.md) | [spec](latvija-personas-kods-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
