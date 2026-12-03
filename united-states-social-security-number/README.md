# Social Security Number (SSN) (United States)

Validate the **Social Security Number (SSN)** of **United States** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Example | `123-45-6789` (compact form `123456789`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

## Format and validation rules

**Format:** 9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

**Rules:** Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/united-states-social-security-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/united-states-social-security-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/united-states-social-security-number-with-specifications/test-vectors.json)
- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`united-states-social-security-number-c`](united-states-social-security-number-c/) | [README](united-states-social-security-number-c/README.md) | [spec](united-states-social-security-number-c/spec/index.md) |
| C++ | [`united-states-social-security-number-cpp`](united-states-social-security-number-cpp/) | [README](united-states-social-security-number-cpp/README.md) | [spec](united-states-social-security-number-cpp/spec/index.md) |
| C# | [`united-states-social-security-number-csharp`](united-states-social-security-number-csharp/) | [README](united-states-social-security-number-csharp/README.md) | [spec](united-states-social-security-number-csharp/spec/index.md) |
| Elixir | [`united-states-social-security-number-elixir`](united-states-social-security-number-elixir/) | [README](united-states-social-security-number-elixir/README.md) | [spec](united-states-social-security-number-elixir/spec/index.md) |
| Go | [`united-states-social-security-number-go`](united-states-social-security-number-go/) | [README](united-states-social-security-number-go/README.md) | [spec](united-states-social-security-number-go/spec/index.md) |
| Java | [`united-states-social-security-number-java`](united-states-social-security-number-java/) | [README](united-states-social-security-number-java/README.md) | [spec](united-states-social-security-number-java/spec/index.md) |
| JavaScript | [`united-states-social-security-number-javascript`](united-states-social-security-number-javascript/) | [README](united-states-social-security-number-javascript/README.md) | [spec](united-states-social-security-number-javascript/spec/index.md) |
| Kotlin | [`united-states-social-security-number-kotlin`](united-states-social-security-number-kotlin/) | [README](united-states-social-security-number-kotlin/README.md) | [spec](united-states-social-security-number-kotlin/spec/index.md) |
| PHP | [`united-states-social-security-number-php`](united-states-social-security-number-php/) | [README](united-states-social-security-number-php/README.md) | [spec](united-states-social-security-number-php/spec/index.md) |
| Python | [`united-states-social-security-number-python`](united-states-social-security-number-python/) | [README](united-states-social-security-number-python/README.md) | [spec](united-states-social-security-number-python/spec/index.md) |
| Ruby | [`united-states-social-security-number-ruby`](united-states-social-security-number-ruby/) | [README](united-states-social-security-number-ruby/README.md) | [spec](united-states-social-security-number-ruby/spec/index.md) |
| Rust | [`united-states-social-security-number-rust`](united-states-social-security-number-rust/) | [README](united-states-social-security-number-rust/README.md) | [spec](united-states-social-security-number-rust/spec/index.md) |
| Swift | [`united-states-social-security-number-swift`](united-states-social-security-number-swift/) | [README](united-states-social-security-number-swift/README.md) | [spec](united-states-social-security-number-swift/spec/index.md) |
| TypeScript | [`united-states-social-security-number-typescript`](united-states-social-security-number-typescript/) | [README](united-states-social-security-number-typescript/README.md) | [spec](united-states-social-security-number-typescript/spec/index.md) |
| Zig | [`united-states-social-security-number-zig`](united-states-social-security-number-zig/) | [README](united-states-social-security-number-zig/README.md) | [spec](united-states-social-security-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
