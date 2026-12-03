# French Social Security Number (NIR) (France)

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
| Example | `2 55 08 14 168 025 38` (compact form `255081416802538`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

## Format and validation rules

**Format:** 15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

**Rules:** Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/france-numero-d-identification-au-repertoire-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/france-numero-d-identification-au-repertoire-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/france-numero-d-identification-au-repertoire-with-specifications/test-vectors.json)
- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`france-numero-d-identification-au-repertoire-c`](france-numero-d-identification-au-repertoire-c/) | [README](france-numero-d-identification-au-repertoire-c/README.md) | [spec](france-numero-d-identification-au-repertoire-c/spec/index.md) |
| C++ | [`france-numero-d-identification-au-repertoire-cpp`](france-numero-d-identification-au-repertoire-cpp/) | [README](france-numero-d-identification-au-repertoire-cpp/README.md) | [spec](france-numero-d-identification-au-repertoire-cpp/spec/index.md) |
| C# | [`france-numero-d-identification-au-repertoire-csharp`](france-numero-d-identification-au-repertoire-csharp/) | [README](france-numero-d-identification-au-repertoire-csharp/README.md) | [spec](france-numero-d-identification-au-repertoire-csharp/spec/index.md) |
| Elixir | [`france-numero-d-identification-au-repertoire-elixir`](france-numero-d-identification-au-repertoire-elixir/) | [README](france-numero-d-identification-au-repertoire-elixir/README.md) | [spec](france-numero-d-identification-au-repertoire-elixir/spec/index.md) |
| Go | [`france-numero-d-identification-au-repertoire-go`](france-numero-d-identification-au-repertoire-go/) | [README](france-numero-d-identification-au-repertoire-go/README.md) | [spec](france-numero-d-identification-au-repertoire-go/spec/index.md) |
| Java | [`france-numero-d-identification-au-repertoire-java`](france-numero-d-identification-au-repertoire-java/) | [README](france-numero-d-identification-au-repertoire-java/README.md) | [spec](france-numero-d-identification-au-repertoire-java/spec/index.md) |
| JavaScript | [`france-numero-d-identification-au-repertoire-javascript`](france-numero-d-identification-au-repertoire-javascript/) | [README](france-numero-d-identification-au-repertoire-javascript/README.md) | [spec](france-numero-d-identification-au-repertoire-javascript/spec/index.md) |
| Kotlin | [`france-numero-d-identification-au-repertoire-kotlin`](france-numero-d-identification-au-repertoire-kotlin/) | [README](france-numero-d-identification-au-repertoire-kotlin/README.md) | [spec](france-numero-d-identification-au-repertoire-kotlin/spec/index.md) |
| PHP | [`france-numero-d-identification-au-repertoire-php`](france-numero-d-identification-au-repertoire-php/) | [README](france-numero-d-identification-au-repertoire-php/README.md) | [spec](france-numero-d-identification-au-repertoire-php/spec/index.md) |
| Python | [`france-numero-d-identification-au-repertoire-python`](france-numero-d-identification-au-repertoire-python/) | [README](france-numero-d-identification-au-repertoire-python/README.md) | [spec](france-numero-d-identification-au-repertoire-python/spec/index.md) |
| Ruby | [`france-numero-d-identification-au-repertoire-ruby`](france-numero-d-identification-au-repertoire-ruby/) | [README](france-numero-d-identification-au-repertoire-ruby/README.md) | [spec](france-numero-d-identification-au-repertoire-ruby/spec/index.md) |
| Rust | [`france-numero-d-identification-au-repertoire-rust`](france-numero-d-identification-au-repertoire-rust/) | [README](france-numero-d-identification-au-repertoire-rust/README.md) | [spec](france-numero-d-identification-au-repertoire-rust/spec/index.md) |
| Swift | [`france-numero-d-identification-au-repertoire-swift`](france-numero-d-identification-au-repertoire-swift/) | [README](france-numero-d-identification-au-repertoire-swift/README.md) | [spec](france-numero-d-identification-au-repertoire-swift/spec/index.md) |
| TypeScript | [`france-numero-d-identification-au-repertoire-typescript`](france-numero-d-identification-au-repertoire-typescript/) | [README](france-numero-d-identification-au-repertoire-typescript/README.md) | [spec](france-numero-d-identification-au-repertoire-typescript/spec/index.md) |
| Zig | [`france-numero-d-identification-au-repertoire-zig`](france-numero-d-identification-au-repertoire-zig/) | [README](france-numero-d-identification-au-repertoire-zig/README.md) | [spec](france-numero-d-identification-au-repertoire-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
