# Individual Healthcare Identifier (IHI) (Australia)

Validate the **Individual Healthcare Identifier (IHI)** of **Australia** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Australia, ISO 3166 code `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Example | `8003 6087 6543 2109` (compact form `8003608765432109`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

**Where to find it:** Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

## Format and validation rules

**Format:** 16 digits assigned by the Healthcare Identifiers Service.

**Rules:** Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/australia-individual-healthcare-identifier-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/australia-individual-healthcare-identifier-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/australia-individual-healthcare-identifier-with-specifications/test-vectors.json)
- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`australia-individual-healthcare-identifier-c`](australia-individual-healthcare-identifier-c/) | [README](australia-individual-healthcare-identifier-c/README.md) | [spec](australia-individual-healthcare-identifier-c/spec/index.md) |
| C++ | [`australia-individual-healthcare-identifier-cpp`](australia-individual-healthcare-identifier-cpp/) | [README](australia-individual-healthcare-identifier-cpp/README.md) | [spec](australia-individual-healthcare-identifier-cpp/spec/index.md) |
| C# | [`australia-individual-healthcare-identifier-csharp`](australia-individual-healthcare-identifier-csharp/) | [README](australia-individual-healthcare-identifier-csharp/README.md) | [spec](australia-individual-healthcare-identifier-csharp/spec/index.md) |
| Elixir | [`australia-individual-healthcare-identifier-elixir`](australia-individual-healthcare-identifier-elixir/) | [README](australia-individual-healthcare-identifier-elixir/README.md) | [spec](australia-individual-healthcare-identifier-elixir/spec/index.md) |
| Go | [`australia-individual-healthcare-identifier-go`](australia-individual-healthcare-identifier-go/) | [README](australia-individual-healthcare-identifier-go/README.md) | [spec](australia-individual-healthcare-identifier-go/spec/index.md) |
| Java | [`australia-individual-healthcare-identifier-java`](australia-individual-healthcare-identifier-java/) | [README](australia-individual-healthcare-identifier-java/README.md) | [spec](australia-individual-healthcare-identifier-java/spec/index.md) |
| JavaScript | [`australia-individual-healthcare-identifier-javascript`](australia-individual-healthcare-identifier-javascript/) | [README](australia-individual-healthcare-identifier-javascript/README.md) | [spec](australia-individual-healthcare-identifier-javascript/spec/index.md) |
| Kotlin | [`australia-individual-healthcare-identifier-kotlin`](australia-individual-healthcare-identifier-kotlin/) | [README](australia-individual-healthcare-identifier-kotlin/README.md) | [spec](australia-individual-healthcare-identifier-kotlin/spec/index.md) |
| PHP | [`australia-individual-healthcare-identifier-php`](australia-individual-healthcare-identifier-php/) | [README](australia-individual-healthcare-identifier-php/README.md) | [spec](australia-individual-healthcare-identifier-php/spec/index.md) |
| Python | [`australia-individual-healthcare-identifier-python`](australia-individual-healthcare-identifier-python/) | [README](australia-individual-healthcare-identifier-python/README.md) | [spec](australia-individual-healthcare-identifier-python/spec/index.md) |
| Ruby | [`australia-individual-healthcare-identifier-ruby`](australia-individual-healthcare-identifier-ruby/) | [README](australia-individual-healthcare-identifier-ruby/README.md) | [spec](australia-individual-healthcare-identifier-ruby/spec/index.md) |
| Rust | [`australia-individual-healthcare-identifier-rust`](australia-individual-healthcare-identifier-rust/) | [README](australia-individual-healthcare-identifier-rust/README.md) | [spec](australia-individual-healthcare-identifier-rust/spec/index.md) |
| Swift | [`australia-individual-healthcare-identifier-swift`](australia-individual-healthcare-identifier-swift/) | [README](australia-individual-healthcare-identifier-swift/README.md) | [spec](australia-individual-healthcare-identifier-swift/spec/index.md) |
| TypeScript | [`australia-individual-healthcare-identifier-typescript`](australia-individual-healthcare-identifier-typescript/) | [README](australia-individual-healthcare-identifier-typescript/README.md) | [spec](australia-individual-healthcare-identifier-typescript/spec/index.md) |
| Zig | [`australia-individual-healthcare-identifier-zig`](australia-individual-healthcare-identifier-zig/) | [README](australia-individual-healthcare-identifier-zig/README.md) | [spec](australia-individual-healthcare-identifier-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
