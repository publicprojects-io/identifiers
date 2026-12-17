# Personal Identification Number (PIN) (Kyrgyzstan)

Validate the **Personal Identification Number (PIN)** of **Kyrgyzstan** — Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) (Кыргызстан (Kyrgyzstan)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
| Identifier | Personal Identification Number (PIN) |
| Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
| Example | `21501199010012` (compact form `21501199010012`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date` |

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

**Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth certificates; used as the tax number on tax and social-insurance documents.

## Format and validation rules

**Format:** Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

**Rules:** Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN); a legal entity's begins with 0.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-c`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-c/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-c/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-c/spec/index.md) |
| C++ | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-cpp`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-cpp/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-cpp/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-cpp/spec/index.md) |
| C# | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-csharp`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-csharp/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-csharp/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-csharp/spec/index.md) |
| Elixir | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-elixir`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-elixir/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-elixir/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-elixir/spec/index.md) |
| Go | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-go`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-go/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-go/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-go/spec/index.md) |
| Java | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-java`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-java/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-java/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-java/spec/index.md) |
| JavaScript | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-javascript`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-javascript/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-javascript/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-javascript/spec/index.md) |
| Kotlin | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-kotlin`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-kotlin/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-kotlin/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-kotlin/spec/index.md) |
| PHP | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-php`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-php/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-php/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-php/spec/index.md) |
| Python | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-python`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-python/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-python/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-python/spec/index.md) |
| Ruby | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-ruby`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-ruby/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-ruby/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-ruby/spec/index.md) |
| Rust | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-rust`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-rust/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-rust/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-rust/spec/index.md) |
| Swift | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-swift`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-swift/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-swift/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-swift/spec/index.md) |
| TypeScript | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-typescript`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-typescript/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-typescript/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-typescript/spec/index.md) |
| Zig | [`kyrgyzstan-zheke-identifikatsiyalyk-nomer-zig`](kyrgyzstan-zheke-identifikatsiyalyk-nomer-zig/) | [README](kyrgyzstan-zheke-identifikatsiyalyk-nomer-zig/README.md) | [spec](kyrgyzstan-zheke-identifikatsiyalyk-nomer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
