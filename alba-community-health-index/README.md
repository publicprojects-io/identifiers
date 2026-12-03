# Community Health Index (CHI) Number (Scotland)

Validate the **Community Health Index (CHI) Number** of **Scotland** — Community Health Index (CHI) Number (Alba) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Scotland (Alba), ISO 3166 code `GB-SCT` |
| Identifier | Community Health Index (CHI) Number |
| Native name | Community Health Index (CHI) Number |
| Example | `010180 1238` (compact form `0101801238`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check digit.

**Where to find it:** Printed on the NHS Scotland medical card, prescriptions, GP correspondence, hospital appointment letters, and the NHS Inform patient portal.

## Format and validation rules

**Format:** 10 digits encoding date of birth (DDMMYY) + two random digits + a sex digit (odd male, even female) + a Modulus-11 check digit.

**Rules:** Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights 10 down to 2, the same check as the NHS number; a check of 10 is never issued.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/alba-community-health-index-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/alba-community-health-index-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/alba-community-health-index-with-specifications/test-vectors.json)
- [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`alba-community-health-index-c`](alba-community-health-index-c/) | [README](alba-community-health-index-c/README.md) | [spec](alba-community-health-index-c/spec/index.md) |
| C++ | [`alba-community-health-index-cpp`](alba-community-health-index-cpp/) | [README](alba-community-health-index-cpp/README.md) | [spec](alba-community-health-index-cpp/spec/index.md) |
| C# | [`alba-community-health-index-csharp`](alba-community-health-index-csharp/) | [README](alba-community-health-index-csharp/README.md) | [spec](alba-community-health-index-csharp/spec/index.md) |
| Elixir | [`alba-community-health-index-elixir`](alba-community-health-index-elixir/) | [README](alba-community-health-index-elixir/README.md) | [spec](alba-community-health-index-elixir/spec/index.md) |
| Go | [`alba-community-health-index-go`](alba-community-health-index-go/) | [README](alba-community-health-index-go/README.md) | [spec](alba-community-health-index-go/spec/index.md) |
| Java | [`alba-community-health-index-java`](alba-community-health-index-java/) | [README](alba-community-health-index-java/README.md) | [spec](alba-community-health-index-java/spec/index.md) |
| JavaScript | [`alba-community-health-index-javascript`](alba-community-health-index-javascript/) | [README](alba-community-health-index-javascript/README.md) | [spec](alba-community-health-index-javascript/spec/index.md) |
| Kotlin | [`alba-community-health-index-kotlin`](alba-community-health-index-kotlin/) | [README](alba-community-health-index-kotlin/README.md) | [spec](alba-community-health-index-kotlin/spec/index.md) |
| PHP | [`alba-community-health-index-php`](alba-community-health-index-php/) | [README](alba-community-health-index-php/README.md) | [spec](alba-community-health-index-php/spec/index.md) |
| Python | [`alba-community-health-index-python`](alba-community-health-index-python/) | [README](alba-community-health-index-python/README.md) | [spec](alba-community-health-index-python/spec/index.md) |
| Ruby | [`alba-community-health-index-ruby`](alba-community-health-index-ruby/) | [README](alba-community-health-index-ruby/README.md) | [spec](alba-community-health-index-ruby/spec/index.md) |
| Rust | [`alba-community-health-index-rust`](alba-community-health-index-rust/) | [README](alba-community-health-index-rust/README.md) | [spec](alba-community-health-index-rust/spec/index.md) |
| Swift | [`alba-community-health-index-swift`](alba-community-health-index-swift/) | [README](alba-community-health-index-swift/README.md) | [spec](alba-community-health-index-swift/spec/index.md) |
| TypeScript | [`alba-community-health-index-typescript`](alba-community-health-index-typescript/) | [README](alba-community-health-index-typescript/README.md) | [spec](alba-community-health-index-typescript/spec/index.md) |
| Zig | [`alba-community-health-index-zig`](alba-community-health-index-zig/) | [README](alba-community-health-index-zig/README.md) | [spec](alba-community-health-index-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
