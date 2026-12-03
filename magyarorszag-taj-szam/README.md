# Social Security Identification Sign (TAJ) (Hungary)

Validate the **Social Security Identification Sign (TAJ)** of **Hungary** — Társadalombiztosítási Azonosító Jel (TAJ) (Magyarország) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Hungary (Magyarország), ISO 3166 code `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
| Example | `111 111 110` (compact form `111111110`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

**Where to find it:** Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

## Format and validation rules

**Format:** Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

**Rules:** Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/magyarorszag-taj-szam-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/magyarorszag-taj-szam-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/magyarorszag-taj-szam-with-specifications/test-vectors.json)
- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`magyarorszag-taj-szam-c`](magyarorszag-taj-szam-c/) | [README](magyarorszag-taj-szam-c/README.md) | [spec](magyarorszag-taj-szam-c/spec/index.md) |
| C++ | [`magyarorszag-taj-szam-cpp`](magyarorszag-taj-szam-cpp/) | [README](magyarorszag-taj-szam-cpp/README.md) | [spec](magyarorszag-taj-szam-cpp/spec/index.md) |
| C# | [`magyarorszag-taj-szam-csharp`](magyarorszag-taj-szam-csharp/) | [README](magyarorszag-taj-szam-csharp/README.md) | [spec](magyarorszag-taj-szam-csharp/spec/index.md) |
| Elixir | [`magyarorszag-taj-szam-elixir`](magyarorszag-taj-szam-elixir/) | [README](magyarorszag-taj-szam-elixir/README.md) | [spec](magyarorszag-taj-szam-elixir/spec/index.md) |
| Go | [`magyarorszag-taj-szam-go`](magyarorszag-taj-szam-go/) | [README](magyarorszag-taj-szam-go/README.md) | [spec](magyarorszag-taj-szam-go/spec/index.md) |
| Java | [`magyarorszag-taj-szam-java`](magyarorszag-taj-szam-java/) | [README](magyarorszag-taj-szam-java/README.md) | [spec](magyarorszag-taj-szam-java/spec/index.md) |
| JavaScript | [`magyarorszag-taj-szam-javascript`](magyarorszag-taj-szam-javascript/) | [README](magyarorszag-taj-szam-javascript/README.md) | [spec](magyarorszag-taj-szam-javascript/spec/index.md) |
| Kotlin | [`magyarorszag-taj-szam-kotlin`](magyarorszag-taj-szam-kotlin/) | [README](magyarorszag-taj-szam-kotlin/README.md) | [spec](magyarorszag-taj-szam-kotlin/spec/index.md) |
| PHP | [`magyarorszag-taj-szam-php`](magyarorszag-taj-szam-php/) | [README](magyarorszag-taj-szam-php/README.md) | [spec](magyarorszag-taj-szam-php/spec/index.md) |
| Python | [`magyarorszag-taj-szam-python`](magyarorszag-taj-szam-python/) | [README](magyarorszag-taj-szam-python/README.md) | [spec](magyarorszag-taj-szam-python/spec/index.md) |
| Ruby | [`magyarorszag-taj-szam-ruby`](magyarorszag-taj-szam-ruby/) | [README](magyarorszag-taj-szam-ruby/README.md) | [spec](magyarorszag-taj-szam-ruby/spec/index.md) |
| Rust | [`magyarorszag-taj-szam-rust`](magyarorszag-taj-szam-rust/) | [README](magyarorszag-taj-szam-rust/README.md) | [spec](magyarorszag-taj-szam-rust/spec/index.md) |
| Swift | [`magyarorszag-taj-szam-swift`](magyarorszag-taj-szam-swift/) | [README](magyarorszag-taj-szam-swift/README.md) | [spec](magyarorszag-taj-szam-swift/spec/index.md) |
| TypeScript | [`magyarorszag-taj-szam-typescript`](magyarorszag-taj-szam-typescript/) | [README](magyarorszag-taj-szam-typescript/README.md) | [spec](magyarorszag-taj-szam-typescript/spec/index.md) |
| Zig | [`magyarorszag-taj-szam-zig`](magyarorszag-taj-szam-zig/) | [README](magyarorszag-taj-szam-zig/README.md) | [spec](magyarorszag-taj-szam-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
