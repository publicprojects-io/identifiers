# MyKad Number (NRIC) (Malaysia)

Validate the **MyKad Number (NRIC)** of **Malaysia** — Nombor Kad Pengenalan (MyKad) (Malaysia) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Malaysia, ISO 3166 code `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Example | `800101-14-5678` (compact form `800101145678`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Date` |

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

## Format and validation rules

**Format:** Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

**Rules:** Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/malaysia-kad-pengenalan-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/malaysia-kad-pengenalan-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/malaysia-kad-pengenalan-with-specifications/test-vectors.json)
- [MyKad](https://en.wikipedia.org/wiki/MyKad)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`malaysia-kad-pengenalan-c`](malaysia-kad-pengenalan-c/) | [README](malaysia-kad-pengenalan-c/README.md) | [spec](malaysia-kad-pengenalan-c/spec/index.md) |
| C++ | [`malaysia-kad-pengenalan-cpp`](malaysia-kad-pengenalan-cpp/) | [README](malaysia-kad-pengenalan-cpp/README.md) | [spec](malaysia-kad-pengenalan-cpp/spec/index.md) |
| C# | [`malaysia-kad-pengenalan-csharp`](malaysia-kad-pengenalan-csharp/) | [README](malaysia-kad-pengenalan-csharp/README.md) | [spec](malaysia-kad-pengenalan-csharp/spec/index.md) |
| Elixir | [`malaysia-kad-pengenalan-elixir`](malaysia-kad-pengenalan-elixir/) | [README](malaysia-kad-pengenalan-elixir/README.md) | [spec](malaysia-kad-pengenalan-elixir/spec/index.md) |
| Go | [`malaysia-kad-pengenalan-go`](malaysia-kad-pengenalan-go/) | [README](malaysia-kad-pengenalan-go/README.md) | [spec](malaysia-kad-pengenalan-go/spec/index.md) |
| Java | [`malaysia-kad-pengenalan-java`](malaysia-kad-pengenalan-java/) | [README](malaysia-kad-pengenalan-java/README.md) | [spec](malaysia-kad-pengenalan-java/spec/index.md) |
| JavaScript | [`malaysia-kad-pengenalan-javascript`](malaysia-kad-pengenalan-javascript/) | [README](malaysia-kad-pengenalan-javascript/README.md) | [spec](malaysia-kad-pengenalan-javascript/spec/index.md) |
| Kotlin | [`malaysia-kad-pengenalan-kotlin`](malaysia-kad-pengenalan-kotlin/) | [README](malaysia-kad-pengenalan-kotlin/README.md) | [spec](malaysia-kad-pengenalan-kotlin/spec/index.md) |
| PHP | [`malaysia-kad-pengenalan-php`](malaysia-kad-pengenalan-php/) | [README](malaysia-kad-pengenalan-php/README.md) | [spec](malaysia-kad-pengenalan-php/spec/index.md) |
| Python | [`malaysia-kad-pengenalan-python`](malaysia-kad-pengenalan-python/) | [README](malaysia-kad-pengenalan-python/README.md) | [spec](malaysia-kad-pengenalan-python/spec/index.md) |
| Ruby | [`malaysia-kad-pengenalan-ruby`](malaysia-kad-pengenalan-ruby/) | [README](malaysia-kad-pengenalan-ruby/README.md) | [spec](malaysia-kad-pengenalan-ruby/spec/index.md) |
| Rust | [`malaysia-kad-pengenalan-rust`](malaysia-kad-pengenalan-rust/) | [README](malaysia-kad-pengenalan-rust/README.md) | [spec](malaysia-kad-pengenalan-rust/spec/index.md) |
| Swift | [`malaysia-kad-pengenalan-swift`](malaysia-kad-pengenalan-swift/) | [README](malaysia-kad-pengenalan-swift/README.md) | [spec](malaysia-kad-pengenalan-swift/spec/index.md) |
| TypeScript | [`malaysia-kad-pengenalan-typescript`](malaysia-kad-pengenalan-typescript/) | [README](malaysia-kad-pengenalan-typescript/README.md) | [spec](malaysia-kad-pengenalan-typescript/spec/index.md) |
| Zig | [`malaysia-kad-pengenalan-zig`](malaysia-kad-pengenalan-zig/) | [README](malaysia-kad-pengenalan-zig/README.md) | [spec](malaysia-kad-pengenalan-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
