# National Insurance Number (NINO) (United Kingdom)

Validate the **National Insurance Number (NINO)** of **United Kingdom** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Example | `AB 12 34 56 C` (compact form `AB123456C`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

## Format and validation rules

**Format:** two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

**Rules:** Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/united-kingdom-national-insurance-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/united-kingdom-national-insurance-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/united-kingdom-national-insurance-number-with-specifications/test-vectors.json)
- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`united-kingdom-national-insurance-number-c`](united-kingdom-national-insurance-number-c/) | [README](united-kingdom-national-insurance-number-c/README.md) | [spec](united-kingdom-national-insurance-number-c/spec/index.md) |
| C++ | [`united-kingdom-national-insurance-number-cpp`](united-kingdom-national-insurance-number-cpp/) | [README](united-kingdom-national-insurance-number-cpp/README.md) | [spec](united-kingdom-national-insurance-number-cpp/spec/index.md) |
| C# | [`united-kingdom-national-insurance-number-csharp`](united-kingdom-national-insurance-number-csharp/) | [README](united-kingdom-national-insurance-number-csharp/README.md) | [spec](united-kingdom-national-insurance-number-csharp/spec/index.md) |
| Elixir | [`united-kingdom-national-insurance-number-elixir`](united-kingdom-national-insurance-number-elixir/) | [README](united-kingdom-national-insurance-number-elixir/README.md) | [spec](united-kingdom-national-insurance-number-elixir/spec/index.md) |
| Go | [`united-kingdom-national-insurance-number-go`](united-kingdom-national-insurance-number-go/) | [README](united-kingdom-national-insurance-number-go/README.md) | [spec](united-kingdom-national-insurance-number-go/spec/index.md) |
| Java | [`united-kingdom-national-insurance-number-java`](united-kingdom-national-insurance-number-java/) | [README](united-kingdom-national-insurance-number-java/README.md) | [spec](united-kingdom-national-insurance-number-java/spec/index.md) |
| JavaScript | [`united-kingdom-national-insurance-number-javascript`](united-kingdom-national-insurance-number-javascript/) | [README](united-kingdom-national-insurance-number-javascript/README.md) | [spec](united-kingdom-national-insurance-number-javascript/spec/index.md) |
| Kotlin | [`united-kingdom-national-insurance-number-kotlin`](united-kingdom-national-insurance-number-kotlin/) | [README](united-kingdom-national-insurance-number-kotlin/README.md) | [spec](united-kingdom-national-insurance-number-kotlin/spec/index.md) |
| PHP | [`united-kingdom-national-insurance-number-php`](united-kingdom-national-insurance-number-php/) | [README](united-kingdom-national-insurance-number-php/README.md) | [spec](united-kingdom-national-insurance-number-php/spec/index.md) |
| Python | [`united-kingdom-national-insurance-number-python`](united-kingdom-national-insurance-number-python/) | [README](united-kingdom-national-insurance-number-python/README.md) | [spec](united-kingdom-national-insurance-number-python/spec/index.md) |
| Ruby | [`united-kingdom-national-insurance-number-ruby`](united-kingdom-national-insurance-number-ruby/) | [README](united-kingdom-national-insurance-number-ruby/README.md) | [spec](united-kingdom-national-insurance-number-ruby/spec/index.md) |
| Rust | [`united-kingdom-national-insurance-number-rust`](united-kingdom-national-insurance-number-rust/) | [README](united-kingdom-national-insurance-number-rust/README.md) | [spec](united-kingdom-national-insurance-number-rust/spec/index.md) |
| Swift | [`united-kingdom-national-insurance-number-swift`](united-kingdom-national-insurance-number-swift/) | [README](united-kingdom-national-insurance-number-swift/README.md) | [spec](united-kingdom-national-insurance-number-swift/spec/index.md) |
| TypeScript | [`united-kingdom-national-insurance-number-typescript`](united-kingdom-national-insurance-number-typescript/) | [README](united-kingdom-national-insurance-number-typescript/README.md) | [spec](united-kingdom-national-insurance-number-typescript/spec/index.md) |
| Zig | [`united-kingdom-national-insurance-number-zig`](united-kingdom-national-insurance-number-zig/) | [README](united-kingdom-national-insurance-number-zig/README.md) | [spec](united-kingdom-national-insurance-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
