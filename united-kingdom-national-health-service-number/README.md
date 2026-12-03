# National Health Service (NHS) Number (United Kingdom)

Validate the **National Health Service (NHS) Number** of **United Kingdom** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Example | `943 476 5919` (compact form `9434765919`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

**Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

## Format and validation rules

**Format:** 10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

**Rules:** Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/united-kingdom-national-health-service-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/united-kingdom-national-health-service-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/united-kingdom-national-health-service-number-with-specifications/test-vectors.json)
- [NHS number](https://en.wikipedia.org/wiki/NHS_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`united-kingdom-national-health-service-number-c`](united-kingdom-national-health-service-number-c/) | [README](united-kingdom-national-health-service-number-c/README.md) | [spec](united-kingdom-national-health-service-number-c/spec/index.md) |
| C++ | [`united-kingdom-national-health-service-number-cpp`](united-kingdom-national-health-service-number-cpp/) | [README](united-kingdom-national-health-service-number-cpp/README.md) | [spec](united-kingdom-national-health-service-number-cpp/spec/index.md) |
| C# | [`united-kingdom-national-health-service-number-csharp`](united-kingdom-national-health-service-number-csharp/) | [README](united-kingdom-national-health-service-number-csharp/README.md) | [spec](united-kingdom-national-health-service-number-csharp/spec/index.md) |
| Elixir | [`united-kingdom-national-health-service-number-elixir`](united-kingdom-national-health-service-number-elixir/) | [README](united-kingdom-national-health-service-number-elixir/README.md) | [spec](united-kingdom-national-health-service-number-elixir/spec/index.md) |
| Go | [`united-kingdom-national-health-service-number-go`](united-kingdom-national-health-service-number-go/) | [README](united-kingdom-national-health-service-number-go/README.md) | [spec](united-kingdom-national-health-service-number-go/spec/index.md) |
| Java | [`united-kingdom-national-health-service-number-java`](united-kingdom-national-health-service-number-java/) | [README](united-kingdom-national-health-service-number-java/README.md) | [spec](united-kingdom-national-health-service-number-java/spec/index.md) |
| JavaScript | [`united-kingdom-national-health-service-number-javascript`](united-kingdom-national-health-service-number-javascript/) | [README](united-kingdom-national-health-service-number-javascript/README.md) | [spec](united-kingdom-national-health-service-number-javascript/spec/index.md) |
| Kotlin | [`united-kingdom-national-health-service-number-kotlin`](united-kingdom-national-health-service-number-kotlin/) | [README](united-kingdom-national-health-service-number-kotlin/README.md) | [spec](united-kingdom-national-health-service-number-kotlin/spec/index.md) |
| PHP | [`united-kingdom-national-health-service-number-php`](united-kingdom-national-health-service-number-php/) | [README](united-kingdom-national-health-service-number-php/README.md) | [spec](united-kingdom-national-health-service-number-php/spec/index.md) |
| Python | [`united-kingdom-national-health-service-number-python`](united-kingdom-national-health-service-number-python/) | [README](united-kingdom-national-health-service-number-python/README.md) | [spec](united-kingdom-national-health-service-number-python/spec/index.md) |
| Ruby | [`united-kingdom-national-health-service-number-ruby`](united-kingdom-national-health-service-number-ruby/) | [README](united-kingdom-national-health-service-number-ruby/README.md) | [spec](united-kingdom-national-health-service-number-ruby/spec/index.md) |
| Rust | [`united-kingdom-national-health-service-number-rust`](united-kingdom-national-health-service-number-rust/) | [README](united-kingdom-national-health-service-number-rust/README.md) | [spec](united-kingdom-national-health-service-number-rust/spec/index.md) |
| Swift | [`united-kingdom-national-health-service-number-swift`](united-kingdom-national-health-service-number-swift/) | [README](united-kingdom-national-health-service-number-swift/README.md) | [spec](united-kingdom-national-health-service-number-swift/spec/index.md) |
| TypeScript | [`united-kingdom-national-health-service-number-typescript`](united-kingdom-national-health-service-number-typescript/) | [README](united-kingdom-national-health-service-number-typescript/README.md) | [spec](united-kingdom-national-health-service-number-typescript/spec/index.md) |
| Zig | [`united-kingdom-national-health-service-number-zig`](united-kingdom-national-health-service-number-zig/) | [README](united-kingdom-national-health-service-number-zig/README.md) | [spec](united-kingdom-national-health-service-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
