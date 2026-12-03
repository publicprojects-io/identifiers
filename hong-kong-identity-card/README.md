# Hong Kong Identity Card Number (Hong Kong)

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Example | `A123456(3)` (compact form `A1234563`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Structure`, `Length`, `Checksum` |

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

## Format and validation rules

**Format:** One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Rules:** One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/hong-kong-identity-card-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/hong-kong-identity-card-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/hong-kong-identity-card-with-specifications/test-vectors.json)
- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`hong-kong-identity-card-c`](hong-kong-identity-card-c/) | [README](hong-kong-identity-card-c/README.md) | [spec](hong-kong-identity-card-c/spec/index.md) |
| C++ | [`hong-kong-identity-card-cpp`](hong-kong-identity-card-cpp/) | [README](hong-kong-identity-card-cpp/README.md) | [spec](hong-kong-identity-card-cpp/spec/index.md) |
| C# | [`hong-kong-identity-card-csharp`](hong-kong-identity-card-csharp/) | [README](hong-kong-identity-card-csharp/README.md) | [spec](hong-kong-identity-card-csharp/spec/index.md) |
| Elixir | [`hong-kong-identity-card-elixir`](hong-kong-identity-card-elixir/) | [README](hong-kong-identity-card-elixir/README.md) | [spec](hong-kong-identity-card-elixir/spec/index.md) |
| Go | [`hong-kong-identity-card-go`](hong-kong-identity-card-go/) | [README](hong-kong-identity-card-go/README.md) | [spec](hong-kong-identity-card-go/spec/index.md) |
| Java | [`hong-kong-identity-card-java`](hong-kong-identity-card-java/) | [README](hong-kong-identity-card-java/README.md) | [spec](hong-kong-identity-card-java/spec/index.md) |
| JavaScript | [`hong-kong-identity-card-javascript`](hong-kong-identity-card-javascript/) | [README](hong-kong-identity-card-javascript/README.md) | [spec](hong-kong-identity-card-javascript/spec/index.md) |
| Kotlin | [`hong-kong-identity-card-kotlin`](hong-kong-identity-card-kotlin/) | [README](hong-kong-identity-card-kotlin/README.md) | [spec](hong-kong-identity-card-kotlin/spec/index.md) |
| PHP | [`hong-kong-identity-card-php`](hong-kong-identity-card-php/) | [README](hong-kong-identity-card-php/README.md) | [spec](hong-kong-identity-card-php/spec/index.md) |
| Python | [`hong-kong-identity-card-python`](hong-kong-identity-card-python/) | [README](hong-kong-identity-card-python/README.md) | [spec](hong-kong-identity-card-python/spec/index.md) |
| Ruby | [`hong-kong-identity-card-ruby`](hong-kong-identity-card-ruby/) | [README](hong-kong-identity-card-ruby/README.md) | [spec](hong-kong-identity-card-ruby/spec/index.md) |
| Rust | [`hong-kong-identity-card-rust`](hong-kong-identity-card-rust/) | [README](hong-kong-identity-card-rust/README.md) | [spec](hong-kong-identity-card-rust/spec/index.md) |
| Swift | [`hong-kong-identity-card-swift`](hong-kong-identity-card-swift/) | [README](hong-kong-identity-card-swift/README.md) | [spec](hong-kong-identity-card-swift/spec/index.md) |
| TypeScript | [`hong-kong-identity-card-typescript`](hong-kong-identity-card-typescript/) | [README](hong-kong-identity-card-typescript/README.md) | [spec](hong-kong-identity-card-typescript/spec/index.md) |
| Zig | [`hong-kong-identity-card-zig`](hong-kong-identity-card-zig/) | [README](hong-kong-identity-card-zig/README.md) | [spec](hong-kong-identity-card-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
