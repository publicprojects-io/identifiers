# National Identification Number (Matricule) (Luxembourg)

Validate the **National Identification Number (Matricule)** of **Luxembourg** — Numéro d'Identification Nationale (Matricule) (Luxembourg) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Luxembourg, ISO 3166 code `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Example | `1893 1201 05732` (compact form `1893120105732`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

## Format and validation rules

**Format:** Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Rules:** Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/luxembourg-matricule-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/luxembourg-matricule-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/luxembourg-matricule-with-specifications/test-vectors.json)
- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`luxembourg-matricule-c`](luxembourg-matricule-c/) | [README](luxembourg-matricule-c/README.md) | [spec](luxembourg-matricule-c/spec/index.md) |
| C++ | [`luxembourg-matricule-cpp`](luxembourg-matricule-cpp/) | [README](luxembourg-matricule-cpp/README.md) | [spec](luxembourg-matricule-cpp/spec/index.md) |
| C# | [`luxembourg-matricule-csharp`](luxembourg-matricule-csharp/) | [README](luxembourg-matricule-csharp/README.md) | [spec](luxembourg-matricule-csharp/spec/index.md) |
| Elixir | [`luxembourg-matricule-elixir`](luxembourg-matricule-elixir/) | [README](luxembourg-matricule-elixir/README.md) | [spec](luxembourg-matricule-elixir/spec/index.md) |
| Go | [`luxembourg-matricule-go`](luxembourg-matricule-go/) | [README](luxembourg-matricule-go/README.md) | [spec](luxembourg-matricule-go/spec/index.md) |
| Java | [`luxembourg-matricule-java`](luxembourg-matricule-java/) | [README](luxembourg-matricule-java/README.md) | [spec](luxembourg-matricule-java/spec/index.md) |
| JavaScript | [`luxembourg-matricule-javascript`](luxembourg-matricule-javascript/) | [README](luxembourg-matricule-javascript/README.md) | [spec](luxembourg-matricule-javascript/spec/index.md) |
| Kotlin | [`luxembourg-matricule-kotlin`](luxembourg-matricule-kotlin/) | [README](luxembourg-matricule-kotlin/README.md) | [spec](luxembourg-matricule-kotlin/spec/index.md) |
| PHP | [`luxembourg-matricule-php`](luxembourg-matricule-php/) | [README](luxembourg-matricule-php/README.md) | [spec](luxembourg-matricule-php/spec/index.md) |
| Python | [`luxembourg-matricule-python`](luxembourg-matricule-python/) | [README](luxembourg-matricule-python/README.md) | [spec](luxembourg-matricule-python/spec/index.md) |
| Ruby | [`luxembourg-matricule-ruby`](luxembourg-matricule-ruby/) | [README](luxembourg-matricule-ruby/README.md) | [spec](luxembourg-matricule-ruby/spec/index.md) |
| Rust | [`luxembourg-matricule-rust`](luxembourg-matricule-rust/) | [README](luxembourg-matricule-rust/README.md) | [spec](luxembourg-matricule-rust/spec/index.md) |
| Swift | [`luxembourg-matricule-swift`](luxembourg-matricule-swift/) | [README](luxembourg-matricule-swift/README.md) | [spec](luxembourg-matricule-swift/spec/index.md) |
| TypeScript | [`luxembourg-matricule-typescript`](luxembourg-matricule-typescript/) | [README](luxembourg-matricule-typescript/README.md) | [spec](luxembourg-matricule-typescript/spec/index.md) |
| Zig | [`luxembourg-matricule-zig`](luxembourg-matricule-zig/) | [README](luxembourg-matricule-zig/README.md) | [spec](luxembourg-matricule-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
