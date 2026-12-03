# National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore)

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Example | `S1234567D` (compact form `S1234567D`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

## Format and validation rules

**Format:** One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Rules:** A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/singapore-national-registration-identity-card-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/singapore-national-registration-identity-card-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/singapore-national-registration-identity-card-with-specifications/test-vectors.json)
- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`singapore-national-registration-identity-card-c`](singapore-national-registration-identity-card-c/) | [README](singapore-national-registration-identity-card-c/README.md) | [spec](singapore-national-registration-identity-card-c/spec/index.md) |
| C++ | [`singapore-national-registration-identity-card-cpp`](singapore-national-registration-identity-card-cpp/) | [README](singapore-national-registration-identity-card-cpp/README.md) | [spec](singapore-national-registration-identity-card-cpp/spec/index.md) |
| C# | [`singapore-national-registration-identity-card-csharp`](singapore-national-registration-identity-card-csharp/) | [README](singapore-national-registration-identity-card-csharp/README.md) | [spec](singapore-national-registration-identity-card-csharp/spec/index.md) |
| Elixir | [`singapore-national-registration-identity-card-elixir`](singapore-national-registration-identity-card-elixir/) | [README](singapore-national-registration-identity-card-elixir/README.md) | [spec](singapore-national-registration-identity-card-elixir/spec/index.md) |
| Go | [`singapore-national-registration-identity-card-go`](singapore-national-registration-identity-card-go/) | [README](singapore-national-registration-identity-card-go/README.md) | [spec](singapore-national-registration-identity-card-go/spec/index.md) |
| Java | [`singapore-national-registration-identity-card-java`](singapore-national-registration-identity-card-java/) | [README](singapore-national-registration-identity-card-java/README.md) | [spec](singapore-national-registration-identity-card-java/spec/index.md) |
| JavaScript | [`singapore-national-registration-identity-card-javascript`](singapore-national-registration-identity-card-javascript/) | [README](singapore-national-registration-identity-card-javascript/README.md) | [spec](singapore-national-registration-identity-card-javascript/spec/index.md) |
| Kotlin | [`singapore-national-registration-identity-card-kotlin`](singapore-national-registration-identity-card-kotlin/) | [README](singapore-national-registration-identity-card-kotlin/README.md) | [spec](singapore-national-registration-identity-card-kotlin/spec/index.md) |
| PHP | [`singapore-national-registration-identity-card-php`](singapore-national-registration-identity-card-php/) | [README](singapore-national-registration-identity-card-php/README.md) | [spec](singapore-national-registration-identity-card-php/spec/index.md) |
| Python | [`singapore-national-registration-identity-card-python`](singapore-national-registration-identity-card-python/) | [README](singapore-national-registration-identity-card-python/README.md) | [spec](singapore-national-registration-identity-card-python/spec/index.md) |
| Ruby | [`singapore-national-registration-identity-card-ruby`](singapore-national-registration-identity-card-ruby/) | [README](singapore-national-registration-identity-card-ruby/README.md) | [spec](singapore-national-registration-identity-card-ruby/spec/index.md) |
| Rust | [`singapore-national-registration-identity-card-rust`](singapore-national-registration-identity-card-rust/) | [README](singapore-national-registration-identity-card-rust/README.md) | [spec](singapore-national-registration-identity-card-rust/spec/index.md) |
| Swift | [`singapore-national-registration-identity-card-swift`](singapore-national-registration-identity-card-swift/) | [README](singapore-national-registration-identity-card-swift/README.md) | [spec](singapore-national-registration-identity-card-swift/spec/index.md) |
| TypeScript | [`singapore-national-registration-identity-card-typescript`](singapore-national-registration-identity-card-typescript/) | [README](singapore-national-registration-identity-card-typescript/README.md) | [spec](singapore-national-registration-identity-card-typescript/spec/index.md) |
| Zig | [`singapore-national-registration-identity-card-zig`](singapore-national-registration-identity-card-zig/) | [README](singapore-national-registration-identity-card-zig/README.md) | [spec](singapore-national-registration-identity-card-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
