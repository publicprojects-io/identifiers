# Individual Health Identifier (IHI) (Eire)

Validate the **Individual Health Identifier (IHI)** of **Eire** — Individual Health Identifier (IHI) (Éire / Eire) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Eire (Éire / Eire), ISO 3166 code `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Example | `1234567890` (compact form `1234567890`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

**Where to find it:** HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

## Format and validation rules

**Format:** 10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

**Rules:** Ten digits. The Health Service Executive does not publish a check algorithm.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/eire-individual-health-identifier-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/eire-individual-health-identifier-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/eire-individual-health-identifier-with-specifications/test-vectors.json)
- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`eire-individual-health-identifier-c`](eire-individual-health-identifier-c/) | [README](eire-individual-health-identifier-c/README.md) | [spec](eire-individual-health-identifier-c/spec/index.md) |
| C++ | [`eire-individual-health-identifier-cpp`](eire-individual-health-identifier-cpp/) | [README](eire-individual-health-identifier-cpp/README.md) | [spec](eire-individual-health-identifier-cpp/spec/index.md) |
| C# | [`eire-individual-health-identifier-csharp`](eire-individual-health-identifier-csharp/) | [README](eire-individual-health-identifier-csharp/README.md) | [spec](eire-individual-health-identifier-csharp/spec/index.md) |
| Elixir | [`eire-individual-health-identifier-elixir`](eire-individual-health-identifier-elixir/) | [README](eire-individual-health-identifier-elixir/README.md) | [spec](eire-individual-health-identifier-elixir/spec/index.md) |
| Go | [`eire-individual-health-identifier-go`](eire-individual-health-identifier-go/) | [README](eire-individual-health-identifier-go/README.md) | [spec](eire-individual-health-identifier-go/spec/index.md) |
| Java | [`eire-individual-health-identifier-java`](eire-individual-health-identifier-java/) | [README](eire-individual-health-identifier-java/README.md) | [spec](eire-individual-health-identifier-java/spec/index.md) |
| JavaScript | [`eire-individual-health-identifier-javascript`](eire-individual-health-identifier-javascript/) | [README](eire-individual-health-identifier-javascript/README.md) | [spec](eire-individual-health-identifier-javascript/spec/index.md) |
| Kotlin | [`eire-individual-health-identifier-kotlin`](eire-individual-health-identifier-kotlin/) | [README](eire-individual-health-identifier-kotlin/README.md) | [spec](eire-individual-health-identifier-kotlin/spec/index.md) |
| PHP | [`eire-individual-health-identifier-php`](eire-individual-health-identifier-php/) | [README](eire-individual-health-identifier-php/README.md) | [spec](eire-individual-health-identifier-php/spec/index.md) |
| Python | [`eire-individual-health-identifier-python`](eire-individual-health-identifier-python/) | [README](eire-individual-health-identifier-python/README.md) | [spec](eire-individual-health-identifier-python/spec/index.md) |
| Ruby | [`eire-individual-health-identifier-ruby`](eire-individual-health-identifier-ruby/) | [README](eire-individual-health-identifier-ruby/README.md) | [spec](eire-individual-health-identifier-ruby/spec/index.md) |
| Rust | [`eire-individual-health-identifier-rust`](eire-individual-health-identifier-rust/) | [README](eire-individual-health-identifier-rust/README.md) | [spec](eire-individual-health-identifier-rust/spec/index.md) |
| Swift | [`eire-individual-health-identifier-swift`](eire-individual-health-identifier-swift/) | [README](eire-individual-health-identifier-swift/README.md) | [spec](eire-individual-health-identifier-swift/spec/index.md) |
| TypeScript | [`eire-individual-health-identifier-typescript`](eire-individual-health-identifier-typescript/) | [README](eire-individual-health-identifier-typescript/README.md) | [spec](eire-individual-health-identifier-typescript/spec/index.md) |
| Zig | [`eire-individual-health-identifier-zig`](eire-individual-health-identifier-zig/) | [README](eire-individual-health-identifier-zig/README.md) | [spec](eire-individual-health-identifier-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
