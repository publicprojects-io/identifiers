# Health and Care (H&C) Number (Tuaisceart Eireann)

Validate the **Health and Care (H&C) Number** of **Tuaisceart Eireann** — Health and Care (H&C) Number (Tuaisceart Eireann / Tuaisceart Éireann) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann), ISO 3166 code `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Example | `943 476 5919` (compact form `9434765919`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

**Where to find it:** HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

## Format and validation rules

**Format:** 10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.

**Rules:** Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/tuaisceart-eireann-health-and-care-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/tuaisceart-eireann-health-and-care-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/tuaisceart-eireann-health-and-care-number-with-specifications/test-vectors.json)
- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`tuaisceart-eireann-health-and-care-number-c`](tuaisceart-eireann-health-and-care-number-c/) | [README](tuaisceart-eireann-health-and-care-number-c/README.md) | [spec](tuaisceart-eireann-health-and-care-number-c/spec/index.md) |
| C++ | [`tuaisceart-eireann-health-and-care-number-cpp`](tuaisceart-eireann-health-and-care-number-cpp/) | [README](tuaisceart-eireann-health-and-care-number-cpp/README.md) | [spec](tuaisceart-eireann-health-and-care-number-cpp/spec/index.md) |
| C# | [`tuaisceart-eireann-health-and-care-number-csharp`](tuaisceart-eireann-health-and-care-number-csharp/) | [README](tuaisceart-eireann-health-and-care-number-csharp/README.md) | [spec](tuaisceart-eireann-health-and-care-number-csharp/spec/index.md) |
| Elixir | [`tuaisceart-eireann-health-and-care-number-elixir`](tuaisceart-eireann-health-and-care-number-elixir/) | [README](tuaisceart-eireann-health-and-care-number-elixir/README.md) | [spec](tuaisceart-eireann-health-and-care-number-elixir/spec/index.md) |
| Go | [`tuaisceart-eireann-health-and-care-number-go`](tuaisceart-eireann-health-and-care-number-go/) | [README](tuaisceart-eireann-health-and-care-number-go/README.md) | [spec](tuaisceart-eireann-health-and-care-number-go/spec/index.md) |
| Java | [`tuaisceart-eireann-health-and-care-number-java`](tuaisceart-eireann-health-and-care-number-java/) | [README](tuaisceart-eireann-health-and-care-number-java/README.md) | [spec](tuaisceart-eireann-health-and-care-number-java/spec/index.md) |
| JavaScript | [`tuaisceart-eireann-health-and-care-number-javascript`](tuaisceart-eireann-health-and-care-number-javascript/) | [README](tuaisceart-eireann-health-and-care-number-javascript/README.md) | [spec](tuaisceart-eireann-health-and-care-number-javascript/spec/index.md) |
| Kotlin | [`tuaisceart-eireann-health-and-care-number-kotlin`](tuaisceart-eireann-health-and-care-number-kotlin/) | [README](tuaisceart-eireann-health-and-care-number-kotlin/README.md) | [spec](tuaisceart-eireann-health-and-care-number-kotlin/spec/index.md) |
| PHP | [`tuaisceart-eireann-health-and-care-number-php`](tuaisceart-eireann-health-and-care-number-php/) | [README](tuaisceart-eireann-health-and-care-number-php/README.md) | [spec](tuaisceart-eireann-health-and-care-number-php/spec/index.md) |
| Python | [`tuaisceart-eireann-health-and-care-number-python`](tuaisceart-eireann-health-and-care-number-python/) | [README](tuaisceart-eireann-health-and-care-number-python/README.md) | [spec](tuaisceart-eireann-health-and-care-number-python/spec/index.md) |
| Ruby | [`tuaisceart-eireann-health-and-care-number-ruby`](tuaisceart-eireann-health-and-care-number-ruby/) | [README](tuaisceart-eireann-health-and-care-number-ruby/README.md) | [spec](tuaisceart-eireann-health-and-care-number-ruby/spec/index.md) |
| Rust | [`tuaisceart-eireann-health-and-care-number-rust`](tuaisceart-eireann-health-and-care-number-rust/) | [README](tuaisceart-eireann-health-and-care-number-rust/README.md) | [spec](tuaisceart-eireann-health-and-care-number-rust/spec/index.md) |
| Swift | [`tuaisceart-eireann-health-and-care-number-swift`](tuaisceart-eireann-health-and-care-number-swift/) | [README](tuaisceart-eireann-health-and-care-number-swift/README.md) | [spec](tuaisceart-eireann-health-and-care-number-swift/spec/index.md) |
| TypeScript | [`tuaisceart-eireann-health-and-care-number-typescript`](tuaisceart-eireann-health-and-care-number-typescript/) | [README](tuaisceart-eireann-health-and-care-number-typescript/README.md) | [spec](tuaisceart-eireann-health-and-care-number-typescript/spec/index.md) |
| Zig | [`tuaisceart-eireann-health-and-care-number-zig`](tuaisceart-eireann-health-and-care-number-zig/) | [README](tuaisceart-eireann-health-and-care-number-zig/README.md) | [spec](tuaisceart-eireann-health-and-care-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
