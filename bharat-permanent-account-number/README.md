# Permanent Account Number (PAN) (India)

Validate the **Permanent Account Number (PAN)** of **India** — Permanent Account Number (PAN) (भारत (Bhārat)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
| Example | `ABCPE1234F` (compact form `ABCPE1234F`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

**Where to find it:** Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

## Format and validation rules

**Format:** Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

**Rules:** Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/bharat-permanent-account-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/bharat-permanent-account-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/bharat-permanent-account-number-with-specifications/test-vectors.json)
- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`bharat-permanent-account-number-c`](bharat-permanent-account-number-c/) | [README](bharat-permanent-account-number-c/README.md) | [spec](bharat-permanent-account-number-c/spec/index.md) |
| C++ | [`bharat-permanent-account-number-cpp`](bharat-permanent-account-number-cpp/) | [README](bharat-permanent-account-number-cpp/README.md) | [spec](bharat-permanent-account-number-cpp/spec/index.md) |
| C# | [`bharat-permanent-account-number-csharp`](bharat-permanent-account-number-csharp/) | [README](bharat-permanent-account-number-csharp/README.md) | [spec](bharat-permanent-account-number-csharp/spec/index.md) |
| Elixir | [`bharat-permanent-account-number-elixir`](bharat-permanent-account-number-elixir/) | [README](bharat-permanent-account-number-elixir/README.md) | [spec](bharat-permanent-account-number-elixir/spec/index.md) |
| Go | [`bharat-permanent-account-number-go`](bharat-permanent-account-number-go/) | [README](bharat-permanent-account-number-go/README.md) | [spec](bharat-permanent-account-number-go/spec/index.md) |
| Java | [`bharat-permanent-account-number-java`](bharat-permanent-account-number-java/) | [README](bharat-permanent-account-number-java/README.md) | [spec](bharat-permanent-account-number-java/spec/index.md) |
| JavaScript | [`bharat-permanent-account-number-javascript`](bharat-permanent-account-number-javascript/) | [README](bharat-permanent-account-number-javascript/README.md) | [spec](bharat-permanent-account-number-javascript/spec/index.md) |
| Kotlin | [`bharat-permanent-account-number-kotlin`](bharat-permanent-account-number-kotlin/) | [README](bharat-permanent-account-number-kotlin/README.md) | [spec](bharat-permanent-account-number-kotlin/spec/index.md) |
| PHP | [`bharat-permanent-account-number-php`](bharat-permanent-account-number-php/) | [README](bharat-permanent-account-number-php/README.md) | [spec](bharat-permanent-account-number-php/spec/index.md) |
| Python | [`bharat-permanent-account-number-python`](bharat-permanent-account-number-python/) | [README](bharat-permanent-account-number-python/README.md) | [spec](bharat-permanent-account-number-python/spec/index.md) |
| Ruby | [`bharat-permanent-account-number-ruby`](bharat-permanent-account-number-ruby/) | [README](bharat-permanent-account-number-ruby/README.md) | [spec](bharat-permanent-account-number-ruby/spec/index.md) |
| Rust | [`bharat-permanent-account-number-rust`](bharat-permanent-account-number-rust/) | [README](bharat-permanent-account-number-rust/README.md) | [spec](bharat-permanent-account-number-rust/spec/index.md) |
| Swift | [`bharat-permanent-account-number-swift`](bharat-permanent-account-number-swift/) | [README](bharat-permanent-account-number-swift/README.md) | [spec](bharat-permanent-account-number-swift/spec/index.md) |
| TypeScript | [`bharat-permanent-account-number-typescript`](bharat-permanent-account-number-typescript/) | [README](bharat-permanent-account-number-typescript/README.md) | [spec](bharat-permanent-account-number-typescript/spec/index.md) |
| Zig | [`bharat-permanent-account-number-zig`](bharat-permanent-account-number-zig/) | [README](bharat-permanent-account-number-zig/README.md) | [spec](bharat-permanent-account-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
