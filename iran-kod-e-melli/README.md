# National Code (Iran)

Validate the **National Code** of **Iran** — کد ملی (Kod-e Melli) (ایران (Īrān)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Iran (ایران (Īrān)), ISO 3166 code `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Example | `0499370899` (compact form `0499370899`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

**Where to find it:** Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

## Format and validation rules

**Format:** Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

**Rules:** Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/iran-kod-e-melli-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/iran-kod-e-melli-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/iran-kod-e-melli-with-specifications/test-vectors.json)
- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`iran-kod-e-melli-c`](iran-kod-e-melli-c/) | [README](iran-kod-e-melli-c/README.md) | [spec](iran-kod-e-melli-c/spec/index.md) |
| C++ | [`iran-kod-e-melli-cpp`](iran-kod-e-melli-cpp/) | [README](iran-kod-e-melli-cpp/README.md) | [spec](iran-kod-e-melli-cpp/spec/index.md) |
| C# | [`iran-kod-e-melli-csharp`](iran-kod-e-melli-csharp/) | [README](iran-kod-e-melli-csharp/README.md) | [spec](iran-kod-e-melli-csharp/spec/index.md) |
| Elixir | [`iran-kod-e-melli-elixir`](iran-kod-e-melli-elixir/) | [README](iran-kod-e-melli-elixir/README.md) | [spec](iran-kod-e-melli-elixir/spec/index.md) |
| Go | [`iran-kod-e-melli-go`](iran-kod-e-melli-go/) | [README](iran-kod-e-melli-go/README.md) | [spec](iran-kod-e-melli-go/spec/index.md) |
| Java | [`iran-kod-e-melli-java`](iran-kod-e-melli-java/) | [README](iran-kod-e-melli-java/README.md) | [spec](iran-kod-e-melli-java/spec/index.md) |
| JavaScript | [`iran-kod-e-melli-javascript`](iran-kod-e-melli-javascript/) | [README](iran-kod-e-melli-javascript/README.md) | [spec](iran-kod-e-melli-javascript/spec/index.md) |
| Kotlin | [`iran-kod-e-melli-kotlin`](iran-kod-e-melli-kotlin/) | [README](iran-kod-e-melli-kotlin/README.md) | [spec](iran-kod-e-melli-kotlin/spec/index.md) |
| PHP | [`iran-kod-e-melli-php`](iran-kod-e-melli-php/) | [README](iran-kod-e-melli-php/README.md) | [spec](iran-kod-e-melli-php/spec/index.md) |
| Python | [`iran-kod-e-melli-python`](iran-kod-e-melli-python/) | [README](iran-kod-e-melli-python/README.md) | [spec](iran-kod-e-melli-python/spec/index.md) |
| Ruby | [`iran-kod-e-melli-ruby`](iran-kod-e-melli-ruby/) | [README](iran-kod-e-melli-ruby/README.md) | [spec](iran-kod-e-melli-ruby/spec/index.md) |
| Rust | [`iran-kod-e-melli-rust`](iran-kod-e-melli-rust/) | [README](iran-kod-e-melli-rust/README.md) | [spec](iran-kod-e-melli-rust/spec/index.md) |
| Swift | [`iran-kod-e-melli-swift`](iran-kod-e-melli-swift/) | [README](iran-kod-e-melli-swift/README.md) | [spec](iran-kod-e-melli-swift/spec/index.md) |
| TypeScript | [`iran-kod-e-melli-typescript`](iran-kod-e-melli-typescript/) | [README](iran-kod-e-melli-typescript/README.md) | [spec](iran-kod-e-melli-typescript/spec/index.md) |
| Zig | [`iran-kod-e-melli-zig`](iran-kod-e-melli-zig/) | [README](iran-kod-e-melli-zig/README.md) | [spec](iran-kod-e-melli-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
