# Unique Population Registry Code (CURP) (Mexico)

Validate the **Unique Population Registry Code (CURP)** of **Mexico** — Clave Única de Registro de Población (CURP) (México) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Mexico (México), ISO 3166 code `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Example | `GODE561231HDFRRN00` (compact form `GODE561231HDFRRN00`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

**Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

## Format and validation rules

**Format:** Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

**Rules:** Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/mexico-clave-unica-de-registro-de-poblacion-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/mexico-clave-unica-de-registro-de-poblacion-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/mexico-clave-unica-de-registro-de-poblacion-with-specifications/test-vectors.json)
- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`mexico-clave-unica-de-registro-de-poblacion-c`](mexico-clave-unica-de-registro-de-poblacion-c/) | [README](mexico-clave-unica-de-registro-de-poblacion-c/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-c/spec/index.md) |
| C++ | [`mexico-clave-unica-de-registro-de-poblacion-cpp`](mexico-clave-unica-de-registro-de-poblacion-cpp/) | [README](mexico-clave-unica-de-registro-de-poblacion-cpp/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-cpp/spec/index.md) |
| C# | [`mexico-clave-unica-de-registro-de-poblacion-csharp`](mexico-clave-unica-de-registro-de-poblacion-csharp/) | [README](mexico-clave-unica-de-registro-de-poblacion-csharp/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-csharp/spec/index.md) |
| Elixir | [`mexico-clave-unica-de-registro-de-poblacion-elixir`](mexico-clave-unica-de-registro-de-poblacion-elixir/) | [README](mexico-clave-unica-de-registro-de-poblacion-elixir/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-elixir/spec/index.md) |
| Go | [`mexico-clave-unica-de-registro-de-poblacion-go`](mexico-clave-unica-de-registro-de-poblacion-go/) | [README](mexico-clave-unica-de-registro-de-poblacion-go/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-go/spec/index.md) |
| Java | [`mexico-clave-unica-de-registro-de-poblacion-java`](mexico-clave-unica-de-registro-de-poblacion-java/) | [README](mexico-clave-unica-de-registro-de-poblacion-java/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-java/spec/index.md) |
| JavaScript | [`mexico-clave-unica-de-registro-de-poblacion-javascript`](mexico-clave-unica-de-registro-de-poblacion-javascript/) | [README](mexico-clave-unica-de-registro-de-poblacion-javascript/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-javascript/spec/index.md) |
| Kotlin | [`mexico-clave-unica-de-registro-de-poblacion-kotlin`](mexico-clave-unica-de-registro-de-poblacion-kotlin/) | [README](mexico-clave-unica-de-registro-de-poblacion-kotlin/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-kotlin/spec/index.md) |
| PHP | [`mexico-clave-unica-de-registro-de-poblacion-php`](mexico-clave-unica-de-registro-de-poblacion-php/) | [README](mexico-clave-unica-de-registro-de-poblacion-php/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-php/spec/index.md) |
| Python | [`mexico-clave-unica-de-registro-de-poblacion-python`](mexico-clave-unica-de-registro-de-poblacion-python/) | [README](mexico-clave-unica-de-registro-de-poblacion-python/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-python/spec/index.md) |
| Ruby | [`mexico-clave-unica-de-registro-de-poblacion-ruby`](mexico-clave-unica-de-registro-de-poblacion-ruby/) | [README](mexico-clave-unica-de-registro-de-poblacion-ruby/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-ruby/spec/index.md) |
| Rust | [`mexico-clave-unica-de-registro-de-poblacion-rust`](mexico-clave-unica-de-registro-de-poblacion-rust/) | [README](mexico-clave-unica-de-registro-de-poblacion-rust/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-rust/spec/index.md) |
| Swift | [`mexico-clave-unica-de-registro-de-poblacion-swift`](mexico-clave-unica-de-registro-de-poblacion-swift/) | [README](mexico-clave-unica-de-registro-de-poblacion-swift/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-swift/spec/index.md) |
| TypeScript | [`mexico-clave-unica-de-registro-de-poblacion-typescript`](mexico-clave-unica-de-registro-de-poblacion-typescript/) | [README](mexico-clave-unica-de-registro-de-poblacion-typescript/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-typescript/spec/index.md) |
| Zig | [`mexico-clave-unica-de-registro-de-poblacion-zig`](mexico-clave-unica-de-registro-de-poblacion-zig/) | [README](mexico-clave-unica-de-registro-de-poblacion-zig/README.md) | [spec](mexico-clave-unica-de-registro-de-poblacion-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
