# National Register Number (NRN) (Belgium)

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Example | `85.07.30-033.28` (compact form `85073003328`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Structure`, `Checksum` |

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

## Format and validation rules

**Format:** 11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

**Rules:** Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/belgique-numero-de-registre-national-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/belgique-numero-de-registre-national-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/belgique-numero-de-registre-national-with-specifications/test-vectors.json)
- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`belgique-numero-de-registre-national-c`](belgique-numero-de-registre-national-c/) | [README](belgique-numero-de-registre-national-c/README.md) | [spec](belgique-numero-de-registre-national-c/spec/index.md) |
| C++ | [`belgique-numero-de-registre-national-cpp`](belgique-numero-de-registre-national-cpp/) | [README](belgique-numero-de-registre-national-cpp/README.md) | [spec](belgique-numero-de-registre-national-cpp/spec/index.md) |
| C# | [`belgique-numero-de-registre-national-csharp`](belgique-numero-de-registre-national-csharp/) | [README](belgique-numero-de-registre-national-csharp/README.md) | [spec](belgique-numero-de-registre-national-csharp/spec/index.md) |
| Elixir | [`belgique-numero-de-registre-national-elixir`](belgique-numero-de-registre-national-elixir/) | [README](belgique-numero-de-registre-national-elixir/README.md) | [spec](belgique-numero-de-registre-national-elixir/spec/index.md) |
| Go | [`belgique-numero-de-registre-national-go`](belgique-numero-de-registre-national-go/) | [README](belgique-numero-de-registre-national-go/README.md) | [spec](belgique-numero-de-registre-national-go/spec/index.md) |
| Java | [`belgique-numero-de-registre-national-java`](belgique-numero-de-registre-national-java/) | [README](belgique-numero-de-registre-national-java/README.md) | [spec](belgique-numero-de-registre-national-java/spec/index.md) |
| JavaScript | [`belgique-numero-de-registre-national-javascript`](belgique-numero-de-registre-national-javascript/) | [README](belgique-numero-de-registre-national-javascript/README.md) | [spec](belgique-numero-de-registre-national-javascript/spec/index.md) |
| Kotlin | [`belgique-numero-de-registre-national-kotlin`](belgique-numero-de-registre-national-kotlin/) | [README](belgique-numero-de-registre-national-kotlin/README.md) | [spec](belgique-numero-de-registre-national-kotlin/spec/index.md) |
| PHP | [`belgique-numero-de-registre-national-php`](belgique-numero-de-registre-national-php/) | [README](belgique-numero-de-registre-national-php/README.md) | [spec](belgique-numero-de-registre-national-php/spec/index.md) |
| Python | [`belgique-numero-de-registre-national-python`](belgique-numero-de-registre-national-python/) | [README](belgique-numero-de-registre-national-python/README.md) | [spec](belgique-numero-de-registre-national-python/spec/index.md) |
| Ruby | [`belgique-numero-de-registre-national-ruby`](belgique-numero-de-registre-national-ruby/) | [README](belgique-numero-de-registre-national-ruby/README.md) | [spec](belgique-numero-de-registre-national-ruby/spec/index.md) |
| Rust | [`belgique-numero-de-registre-national-rust`](belgique-numero-de-registre-national-rust/) | [README](belgique-numero-de-registre-national-rust/README.md) | [spec](belgique-numero-de-registre-national-rust/spec/index.md) |
| Swift | [`belgique-numero-de-registre-national-swift`](belgique-numero-de-registre-national-swift/) | [README](belgique-numero-de-registre-national-swift/README.md) | [spec](belgique-numero-de-registre-national-swift/spec/index.md) |
| TypeScript | [`belgique-numero-de-registre-national-typescript`](belgique-numero-de-registre-national-typescript/) | [README](belgique-numero-de-registre-national-typescript/README.md) | [spec](belgique-numero-de-registre-national-typescript/spec/index.md) |
| Zig | [`belgique-numero-de-registre-national-zig`](belgique-numero-de-registre-national-zig/) | [README](belgique-numero-de-registre-national-zig/README.md) | [spec](belgique-numero-de-registre-national-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
