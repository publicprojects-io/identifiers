# Citizen Identification Number (CCCD) (Viet Nam)

Validate the **Citizen Identification Number (CCCD)** of **Viet Nam** — Số căn cước công dân (CCCD) (Việt Nam) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Viet Nam (Việt Nam), ISO 3166 code `VN` |
| Identifier | Citizen Identification Number (CCCD) |
| Native name | Số căn cước công dân (CCCD) |
| Example | `001 0 80 123456` (compact form `001080123456`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

**Where to find it:** Printed on the Citizen Identity Card (Căn cước công dân), and used for health insurance, banking, tax and government services.

## Format and validation rules

**Format:** Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

**Rules:** Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two digits of the year of birth, and six random digits. No check digit is published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/viet-nam-can-cuoc-cong-dan-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/viet-nam-can-cuoc-cong-dan-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/viet-nam-can-cuoc-cong-dan-with-specifications/test-vectors.json)
- [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`viet-nam-can-cuoc-cong-dan-c`](viet-nam-can-cuoc-cong-dan-c/) | [README](viet-nam-can-cuoc-cong-dan-c/README.md) | [spec](viet-nam-can-cuoc-cong-dan-c/spec/index.md) |
| C++ | [`viet-nam-can-cuoc-cong-dan-cpp`](viet-nam-can-cuoc-cong-dan-cpp/) | [README](viet-nam-can-cuoc-cong-dan-cpp/README.md) | [spec](viet-nam-can-cuoc-cong-dan-cpp/spec/index.md) |
| C# | [`viet-nam-can-cuoc-cong-dan-csharp`](viet-nam-can-cuoc-cong-dan-csharp/) | [README](viet-nam-can-cuoc-cong-dan-csharp/README.md) | [spec](viet-nam-can-cuoc-cong-dan-csharp/spec/index.md) |
| Elixir | [`viet-nam-can-cuoc-cong-dan-elixir`](viet-nam-can-cuoc-cong-dan-elixir/) | [README](viet-nam-can-cuoc-cong-dan-elixir/README.md) | [spec](viet-nam-can-cuoc-cong-dan-elixir/spec/index.md) |
| Go | [`viet-nam-can-cuoc-cong-dan-go`](viet-nam-can-cuoc-cong-dan-go/) | [README](viet-nam-can-cuoc-cong-dan-go/README.md) | [spec](viet-nam-can-cuoc-cong-dan-go/spec/index.md) |
| Java | [`viet-nam-can-cuoc-cong-dan-java`](viet-nam-can-cuoc-cong-dan-java/) | [README](viet-nam-can-cuoc-cong-dan-java/README.md) | [spec](viet-nam-can-cuoc-cong-dan-java/spec/index.md) |
| JavaScript | [`viet-nam-can-cuoc-cong-dan-javascript`](viet-nam-can-cuoc-cong-dan-javascript/) | [README](viet-nam-can-cuoc-cong-dan-javascript/README.md) | [spec](viet-nam-can-cuoc-cong-dan-javascript/spec/index.md) |
| Kotlin | [`viet-nam-can-cuoc-cong-dan-kotlin`](viet-nam-can-cuoc-cong-dan-kotlin/) | [README](viet-nam-can-cuoc-cong-dan-kotlin/README.md) | [spec](viet-nam-can-cuoc-cong-dan-kotlin/spec/index.md) |
| PHP | [`viet-nam-can-cuoc-cong-dan-php`](viet-nam-can-cuoc-cong-dan-php/) | [README](viet-nam-can-cuoc-cong-dan-php/README.md) | [spec](viet-nam-can-cuoc-cong-dan-php/spec/index.md) |
| Python | [`viet-nam-can-cuoc-cong-dan-python`](viet-nam-can-cuoc-cong-dan-python/) | [README](viet-nam-can-cuoc-cong-dan-python/README.md) | [spec](viet-nam-can-cuoc-cong-dan-python/spec/index.md) |
| Ruby | [`viet-nam-can-cuoc-cong-dan-ruby`](viet-nam-can-cuoc-cong-dan-ruby/) | [README](viet-nam-can-cuoc-cong-dan-ruby/README.md) | [spec](viet-nam-can-cuoc-cong-dan-ruby/spec/index.md) |
| Rust | [`viet-nam-can-cuoc-cong-dan-rust`](viet-nam-can-cuoc-cong-dan-rust/) | [README](viet-nam-can-cuoc-cong-dan-rust/README.md) | [spec](viet-nam-can-cuoc-cong-dan-rust/spec/index.md) |
| Swift | [`viet-nam-can-cuoc-cong-dan-swift`](viet-nam-can-cuoc-cong-dan-swift/) | [README](viet-nam-can-cuoc-cong-dan-swift/README.md) | [spec](viet-nam-can-cuoc-cong-dan-swift/spec/index.md) |
| TypeScript | [`viet-nam-can-cuoc-cong-dan-typescript`](viet-nam-can-cuoc-cong-dan-typescript/) | [README](viet-nam-can-cuoc-cong-dan-typescript/README.md) | [spec](viet-nam-can-cuoc-cong-dan-typescript/spec/index.md) |
| Zig | [`viet-nam-can-cuoc-cong-dan-zig`](viet-nam-can-cuoc-cong-dan-zig/) | [README](viet-nam-can-cuoc-cong-dan-zig/README.md) | [spec](viet-nam-can-cuoc-cong-dan-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
