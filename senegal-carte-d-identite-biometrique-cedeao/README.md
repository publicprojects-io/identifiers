# ECOWAS Biometric Identity Card Number (Senegal)

Validate the **ECOWAS Biometric Identity Card Number** of **Senegal** — Numéro de la carte d'identité biométrique CEDEAO (Sénégal) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Example | `1 01 19800115 12345 6` (compact form `10119800115123456`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date` |

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Where to find it:** Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

## Format and validation rules

**Format:** Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Rules:** Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/senegal-carte-d-identite-biometrique-cedeao-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/senegal-carte-d-identite-biometrique-cedeao-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/senegal-carte-d-identite-biometrique-cedeao-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`senegal-carte-d-identite-biometrique-cedeao-c`](senegal-carte-d-identite-biometrique-cedeao-c/) | [README](senegal-carte-d-identite-biometrique-cedeao-c/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-c/spec/index.md) |
| C++ | [`senegal-carte-d-identite-biometrique-cedeao-cpp`](senegal-carte-d-identite-biometrique-cedeao-cpp/) | [README](senegal-carte-d-identite-biometrique-cedeao-cpp/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-cpp/spec/index.md) |
| C# | [`senegal-carte-d-identite-biometrique-cedeao-csharp`](senegal-carte-d-identite-biometrique-cedeao-csharp/) | [README](senegal-carte-d-identite-biometrique-cedeao-csharp/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-csharp/spec/index.md) |
| Elixir | [`senegal-carte-d-identite-biometrique-cedeao-elixir`](senegal-carte-d-identite-biometrique-cedeao-elixir/) | [README](senegal-carte-d-identite-biometrique-cedeao-elixir/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-elixir/spec/index.md) |
| Go | [`senegal-carte-d-identite-biometrique-cedeao-go`](senegal-carte-d-identite-biometrique-cedeao-go/) | [README](senegal-carte-d-identite-biometrique-cedeao-go/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-go/spec/index.md) |
| Java | [`senegal-carte-d-identite-biometrique-cedeao-java`](senegal-carte-d-identite-biometrique-cedeao-java/) | [README](senegal-carte-d-identite-biometrique-cedeao-java/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-java/spec/index.md) |
| JavaScript | [`senegal-carte-d-identite-biometrique-cedeao-javascript`](senegal-carte-d-identite-biometrique-cedeao-javascript/) | [README](senegal-carte-d-identite-biometrique-cedeao-javascript/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-javascript/spec/index.md) |
| Kotlin | [`senegal-carte-d-identite-biometrique-cedeao-kotlin`](senegal-carte-d-identite-biometrique-cedeao-kotlin/) | [README](senegal-carte-d-identite-biometrique-cedeao-kotlin/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-kotlin/spec/index.md) |
| PHP | [`senegal-carte-d-identite-biometrique-cedeao-php`](senegal-carte-d-identite-biometrique-cedeao-php/) | [README](senegal-carte-d-identite-biometrique-cedeao-php/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-php/spec/index.md) |
| Python | [`senegal-carte-d-identite-biometrique-cedeao-python`](senegal-carte-d-identite-biometrique-cedeao-python/) | [README](senegal-carte-d-identite-biometrique-cedeao-python/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-python/spec/index.md) |
| Ruby | [`senegal-carte-d-identite-biometrique-cedeao-ruby`](senegal-carte-d-identite-biometrique-cedeao-ruby/) | [README](senegal-carte-d-identite-biometrique-cedeao-ruby/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-ruby/spec/index.md) |
| Rust | [`senegal-carte-d-identite-biometrique-cedeao-rust`](senegal-carte-d-identite-biometrique-cedeao-rust/) | [README](senegal-carte-d-identite-biometrique-cedeao-rust/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-rust/spec/index.md) |
| Swift | [`senegal-carte-d-identite-biometrique-cedeao-swift`](senegal-carte-d-identite-biometrique-cedeao-swift/) | [README](senegal-carte-d-identite-biometrique-cedeao-swift/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-swift/spec/index.md) |
| TypeScript | [`senegal-carte-d-identite-biometrique-cedeao-typescript`](senegal-carte-d-identite-biometrique-cedeao-typescript/) | [README](senegal-carte-d-identite-biometrique-cedeao-typescript/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-typescript/spec/index.md) |
| Zig | [`senegal-carte-d-identite-biometrique-cedeao-zig`](senegal-carte-d-identite-biometrique-cedeao-zig/) | [README](senegal-carte-d-identite-biometrique-cedeao-zig/README.md) | [spec](senegal-carte-d-identite-biometrique-cedeao-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
