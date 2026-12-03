# National Health Service (NHS) Number (England)

Validate the **National Health Service (NHS) Number** of **England** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | England, ISO 3166 code `GB-ENG` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Example | `943 476 5919` (compact form `9434765919`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Ten-digit number in 3-3-4 format with a Modulus-11 check digit, allocated through the Personal Demographics Service and used as the key patient identifier across the English NHS.

**Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, the NHS App and NHS login, and online services such as patient.nhs.uk.

## Format and validation rules

**Format:** 10 digits in 3-3-4 format with a Modulus-11 check digit, allocated through the Personal Demographics Service.

**Rules:** Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/england-national-health-service-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/england-national-health-service-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/england-national-health-service-number-with-specifications/test-vectors.json)
- [NHS number](https://en.wikipedia.org/wiki/NHS_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`england-national-health-service-number-c`](england-national-health-service-number-c/) | [README](england-national-health-service-number-c/README.md) | [spec](england-national-health-service-number-c/spec/index.md) |
| C++ | [`england-national-health-service-number-cpp`](england-national-health-service-number-cpp/) | [README](england-national-health-service-number-cpp/README.md) | [spec](england-national-health-service-number-cpp/spec/index.md) |
| C# | [`england-national-health-service-number-csharp`](england-national-health-service-number-csharp/) | [README](england-national-health-service-number-csharp/README.md) | [spec](england-national-health-service-number-csharp/spec/index.md) |
| Elixir | [`england-national-health-service-number-elixir`](england-national-health-service-number-elixir/) | [README](england-national-health-service-number-elixir/README.md) | [spec](england-national-health-service-number-elixir/spec/index.md) |
| Go | [`england-national-health-service-number-go`](england-national-health-service-number-go/) | [README](england-national-health-service-number-go/README.md) | [spec](england-national-health-service-number-go/spec/index.md) |
| Java | [`england-national-health-service-number-java`](england-national-health-service-number-java/) | [README](england-national-health-service-number-java/README.md) | [spec](england-national-health-service-number-java/spec/index.md) |
| JavaScript | [`england-national-health-service-number-javascript`](england-national-health-service-number-javascript/) | [README](england-national-health-service-number-javascript/README.md) | [spec](england-national-health-service-number-javascript/spec/index.md) |
| Kotlin | [`england-national-health-service-number-kotlin`](england-national-health-service-number-kotlin/) | [README](england-national-health-service-number-kotlin/README.md) | [spec](england-national-health-service-number-kotlin/spec/index.md) |
| PHP | [`england-national-health-service-number-php`](england-national-health-service-number-php/) | [README](england-national-health-service-number-php/README.md) | [spec](england-national-health-service-number-php/spec/index.md) |
| Python | [`england-national-health-service-number-python`](england-national-health-service-number-python/) | [README](england-national-health-service-number-python/README.md) | [spec](england-national-health-service-number-python/spec/index.md) |
| Ruby | [`england-national-health-service-number-ruby`](england-national-health-service-number-ruby/) | [README](england-national-health-service-number-ruby/README.md) | [spec](england-national-health-service-number-ruby/spec/index.md) |
| Rust | [`england-national-health-service-number-rust`](england-national-health-service-number-rust/) | [README](england-national-health-service-number-rust/README.md) | [spec](england-national-health-service-number-rust/spec/index.md) |
| Swift | [`england-national-health-service-number-swift`](england-national-health-service-number-swift/) | [README](england-national-health-service-number-swift/README.md) | [spec](england-national-health-service-number-swift/spec/index.md) |
| TypeScript | [`england-national-health-service-number-typescript`](england-national-health-service-number-typescript/) | [README](england-national-health-service-number-typescript/README.md) | [spec](england-national-health-service-number-typescript/spec/index.md) |
| Zig | [`england-national-health-service-number-zig`](england-national-health-service-number-zig/) | [README](england-national-health-service-number-zig/README.md) | [spec](england-national-health-service-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
