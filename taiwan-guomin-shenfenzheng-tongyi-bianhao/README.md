# National Identification Card Number (Taiwan)

Validate the **National Identification Card Number** of **Taiwan** — 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
| Identifier | National Identification Card Number |
| Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
| Example | `A123456789` (compact form `A123456789`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

**Where to find it:** Printed on the National Identification Card (國民身分證) and used for National Health Insurance, banking, tax filing and household registration.

## Format and validation rules

**Format:** One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

**Rules:** A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/taiwan-guomin-shenfenzheng-tongyi-bianhao-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/taiwan-guomin-shenfenzheng-tongyi-bianhao-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/taiwan-guomin-shenfenzheng-tongyi-bianhao-with-specifications/test-vectors.json)
- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-c`](taiwan-guomin-shenfenzheng-tongyi-bianhao-c/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-c/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-c/spec/index.md) |
| C++ | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-cpp`](taiwan-guomin-shenfenzheng-tongyi-bianhao-cpp/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-cpp/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-cpp/spec/index.md) |
| C# | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-csharp`](taiwan-guomin-shenfenzheng-tongyi-bianhao-csharp/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-csharp/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-csharp/spec/index.md) |
| Elixir | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-elixir`](taiwan-guomin-shenfenzheng-tongyi-bianhao-elixir/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-elixir/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-elixir/spec/index.md) |
| Go | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-go`](taiwan-guomin-shenfenzheng-tongyi-bianhao-go/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-go/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-go/spec/index.md) |
| Java | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-java`](taiwan-guomin-shenfenzheng-tongyi-bianhao-java/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-java/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-java/spec/index.md) |
| JavaScript | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-javascript`](taiwan-guomin-shenfenzheng-tongyi-bianhao-javascript/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-javascript/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-javascript/spec/index.md) |
| Kotlin | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-kotlin`](taiwan-guomin-shenfenzheng-tongyi-bianhao-kotlin/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-kotlin/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-kotlin/spec/index.md) |
| PHP | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-php`](taiwan-guomin-shenfenzheng-tongyi-bianhao-php/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-php/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-php/spec/index.md) |
| Python | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-python`](taiwan-guomin-shenfenzheng-tongyi-bianhao-python/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-python/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-python/spec/index.md) |
| Ruby | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-ruby`](taiwan-guomin-shenfenzheng-tongyi-bianhao-ruby/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-ruby/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-ruby/spec/index.md) |
| Rust | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-rust`](taiwan-guomin-shenfenzheng-tongyi-bianhao-rust/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-rust/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-rust/spec/index.md) |
| Swift | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-swift`](taiwan-guomin-shenfenzheng-tongyi-bianhao-swift/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-swift/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-swift/spec/index.md) |
| TypeScript | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-typescript`](taiwan-guomin-shenfenzheng-tongyi-bianhao-typescript/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-typescript/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-typescript/spec/index.md) |
| Zig | [`taiwan-guomin-shenfenzheng-tongyi-bianhao-zig`](taiwan-guomin-shenfenzheng-tongyi-bianhao-zig/) | [README](taiwan-guomin-shenfenzheng-tongyi-bianhao-zig/README.md) | [spec](taiwan-guomin-shenfenzheng-tongyi-bianhao-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
