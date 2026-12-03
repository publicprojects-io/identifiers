# Personal Identification Number of an Individual (PINFL) (Uzbekistan)

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
| Example | `31234567890123` (compact form `31234567890123`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

## Format and validation rules

**Format:** Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Rules:** Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-specifications/test-vectors.json)
- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-c`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-c/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-c/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-c/spec/index.md) |
| C++ | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-cpp`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-cpp/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-cpp/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-cpp/spec/index.md) |
| C# | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-csharp`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-csharp/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-csharp/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-csharp/spec/index.md) |
| Elixir | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-elixir`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-elixir/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-elixir/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-elixir/spec/index.md) |
| Go | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-go`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-go/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-go/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-go/spec/index.md) |
| Java | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-java`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-java/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-java/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-java/spec/index.md) |
| JavaScript | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-javascript`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-javascript/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-javascript/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-javascript/spec/index.md) |
| Kotlin | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-kotlin`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-kotlin/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-kotlin/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-kotlin/spec/index.md) |
| PHP | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-php`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-php/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-php/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-php/spec/index.md) |
| Python | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-python`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-python/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-python/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-python/spec/index.md) |
| Ruby | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-ruby`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-ruby/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-ruby/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-ruby/spec/index.md) |
| Rust | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-rust`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-rust/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-rust/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-rust/spec/index.md) |
| Swift | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-swift`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-swift/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-swift/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-swift/spec/index.md) |
| TypeScript | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-typescript`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-typescript/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-typescript/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-typescript/spec/index.md) |
| Zig | [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-zig`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-zig/) | [README](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-zig/README.md) | [spec](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
