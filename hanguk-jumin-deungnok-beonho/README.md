# Resident Registration Number (RRN) (South Korea)

Validate the **Resident Registration Number (RRN)** of **South Korea** — 주민등록번호 (Jumin Deungnok Beonho) (한국 (Hanguk)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | South Korea (한국 (Hanguk)), ISO 3166 code `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
| Example | `800101-1234567` (compact form `8001011234567`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Date` |

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

**Where to find it:** Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

## Format and validation rules

**Format:** Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve.

**Rules:** Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check digit, so the old check is not applied: only the date.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/hanguk-jumin-deungnok-beonho-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/hanguk-jumin-deungnok-beonho-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/hanguk-jumin-deungnok-beonho-with-specifications/test-vectors.json)
- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`hanguk-jumin-deungnok-beonho-c`](hanguk-jumin-deungnok-beonho-c/) | [README](hanguk-jumin-deungnok-beonho-c/README.md) | [spec](hanguk-jumin-deungnok-beonho-c/spec/index.md) |
| C++ | [`hanguk-jumin-deungnok-beonho-cpp`](hanguk-jumin-deungnok-beonho-cpp/) | [README](hanguk-jumin-deungnok-beonho-cpp/README.md) | [spec](hanguk-jumin-deungnok-beonho-cpp/spec/index.md) |
| C# | [`hanguk-jumin-deungnok-beonho-csharp`](hanguk-jumin-deungnok-beonho-csharp/) | [README](hanguk-jumin-deungnok-beonho-csharp/README.md) | [spec](hanguk-jumin-deungnok-beonho-csharp/spec/index.md) |
| Elixir | [`hanguk-jumin-deungnok-beonho-elixir`](hanguk-jumin-deungnok-beonho-elixir/) | [README](hanguk-jumin-deungnok-beonho-elixir/README.md) | [spec](hanguk-jumin-deungnok-beonho-elixir/spec/index.md) |
| Go | [`hanguk-jumin-deungnok-beonho-go`](hanguk-jumin-deungnok-beonho-go/) | [README](hanguk-jumin-deungnok-beonho-go/README.md) | [spec](hanguk-jumin-deungnok-beonho-go/spec/index.md) |
| Java | [`hanguk-jumin-deungnok-beonho-java`](hanguk-jumin-deungnok-beonho-java/) | [README](hanguk-jumin-deungnok-beonho-java/README.md) | [spec](hanguk-jumin-deungnok-beonho-java/spec/index.md) |
| JavaScript | [`hanguk-jumin-deungnok-beonho-javascript`](hanguk-jumin-deungnok-beonho-javascript/) | [README](hanguk-jumin-deungnok-beonho-javascript/README.md) | [spec](hanguk-jumin-deungnok-beonho-javascript/spec/index.md) |
| Kotlin | [`hanguk-jumin-deungnok-beonho-kotlin`](hanguk-jumin-deungnok-beonho-kotlin/) | [README](hanguk-jumin-deungnok-beonho-kotlin/README.md) | [spec](hanguk-jumin-deungnok-beonho-kotlin/spec/index.md) |
| PHP | [`hanguk-jumin-deungnok-beonho-php`](hanguk-jumin-deungnok-beonho-php/) | [README](hanguk-jumin-deungnok-beonho-php/README.md) | [spec](hanguk-jumin-deungnok-beonho-php/spec/index.md) |
| Python | [`hanguk-jumin-deungnok-beonho-python`](hanguk-jumin-deungnok-beonho-python/) | [README](hanguk-jumin-deungnok-beonho-python/README.md) | [spec](hanguk-jumin-deungnok-beonho-python/spec/index.md) |
| Ruby | [`hanguk-jumin-deungnok-beonho-ruby`](hanguk-jumin-deungnok-beonho-ruby/) | [README](hanguk-jumin-deungnok-beonho-ruby/README.md) | [spec](hanguk-jumin-deungnok-beonho-ruby/spec/index.md) |
| Rust | [`hanguk-jumin-deungnok-beonho-rust`](hanguk-jumin-deungnok-beonho-rust/) | [README](hanguk-jumin-deungnok-beonho-rust/README.md) | [spec](hanguk-jumin-deungnok-beonho-rust/spec/index.md) |
| Swift | [`hanguk-jumin-deungnok-beonho-swift`](hanguk-jumin-deungnok-beonho-swift/) | [README](hanguk-jumin-deungnok-beonho-swift/README.md) | [spec](hanguk-jumin-deungnok-beonho-swift/spec/index.md) |
| TypeScript | [`hanguk-jumin-deungnok-beonho-typescript`](hanguk-jumin-deungnok-beonho-typescript/) | [README](hanguk-jumin-deungnok-beonho-typescript/README.md) | [spec](hanguk-jumin-deungnok-beonho-typescript/spec/index.md) |
| Zig | [`hanguk-jumin-deungnok-beonho-zig`](hanguk-jumin-deungnok-beonho-zig/) | [README](hanguk-jumin-deungnok-beonho-zig/README.md) | [spec](hanguk-jumin-deungnok-beonho-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
