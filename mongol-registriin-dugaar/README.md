# Civil Registration Number (Mongolia)

Validate the **Civil Registration Number** of **Mongolia** — Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Example | `УБ90010112` (compact form `УБ90010112`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date` |

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Where to find it:** Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

## Format and validation rules

**Format:** Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Rules:** Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/mongol-registriin-dugaar-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/mongol-registriin-dugaar-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/mongol-registriin-dugaar-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`mongol-registriin-dugaar-c`](mongol-registriin-dugaar-c/) | [README](mongol-registriin-dugaar-c/README.md) | [spec](mongol-registriin-dugaar-c/spec/index.md) |
| C++ | [`mongol-registriin-dugaar-cpp`](mongol-registriin-dugaar-cpp/) | [README](mongol-registriin-dugaar-cpp/README.md) | [spec](mongol-registriin-dugaar-cpp/spec/index.md) |
| C# | [`mongol-registriin-dugaar-csharp`](mongol-registriin-dugaar-csharp/) | [README](mongol-registriin-dugaar-csharp/README.md) | [spec](mongol-registriin-dugaar-csharp/spec/index.md) |
| Elixir | [`mongol-registriin-dugaar-elixir`](mongol-registriin-dugaar-elixir/) | [README](mongol-registriin-dugaar-elixir/README.md) | [spec](mongol-registriin-dugaar-elixir/spec/index.md) |
| Go | [`mongol-registriin-dugaar-go`](mongol-registriin-dugaar-go/) | [README](mongol-registriin-dugaar-go/README.md) | [spec](mongol-registriin-dugaar-go/spec/index.md) |
| Java | [`mongol-registriin-dugaar-java`](mongol-registriin-dugaar-java/) | [README](mongol-registriin-dugaar-java/README.md) | [spec](mongol-registriin-dugaar-java/spec/index.md) |
| JavaScript | [`mongol-registriin-dugaar-javascript`](mongol-registriin-dugaar-javascript/) | [README](mongol-registriin-dugaar-javascript/README.md) | [spec](mongol-registriin-dugaar-javascript/spec/index.md) |
| Kotlin | [`mongol-registriin-dugaar-kotlin`](mongol-registriin-dugaar-kotlin/) | [README](mongol-registriin-dugaar-kotlin/README.md) | [spec](mongol-registriin-dugaar-kotlin/spec/index.md) |
| PHP | [`mongol-registriin-dugaar-php`](mongol-registriin-dugaar-php/) | [README](mongol-registriin-dugaar-php/README.md) | [spec](mongol-registriin-dugaar-php/spec/index.md) |
| Python | [`mongol-registriin-dugaar-python`](mongol-registriin-dugaar-python/) | [README](mongol-registriin-dugaar-python/README.md) | [spec](mongol-registriin-dugaar-python/spec/index.md) |
| Ruby | [`mongol-registriin-dugaar-ruby`](mongol-registriin-dugaar-ruby/) | [README](mongol-registriin-dugaar-ruby/README.md) | [spec](mongol-registriin-dugaar-ruby/spec/index.md) |
| Rust | [`mongol-registriin-dugaar-rust`](mongol-registriin-dugaar-rust/) | [README](mongol-registriin-dugaar-rust/README.md) | [spec](mongol-registriin-dugaar-rust/spec/index.md) |
| Swift | [`mongol-registriin-dugaar-swift`](mongol-registriin-dugaar-swift/) | [README](mongol-registriin-dugaar-swift/README.md) | [spec](mongol-registriin-dugaar-swift/spec/index.md) |
| TypeScript | [`mongol-registriin-dugaar-typescript`](mongol-registriin-dugaar-typescript/) | [README](mongol-registriin-dugaar-typescript/README.md) | [spec](mongol-registriin-dugaar-typescript/spec/index.md) |
| Zig | [`mongol-registriin-dugaar-zig`](mongol-registriin-dugaar-zig/) | [README](mongol-registriin-dugaar-zig/README.md) | [spec](mongol-registriin-dugaar-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
