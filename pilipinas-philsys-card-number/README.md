# PhilSys Card Number (PCN) (Philippines)

Validate the **PhilSys Card Number (PCN)** of **Philippines** — PhilSys Card Number (PCN) (Pilipinas) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Philippines (Pilipinas), ISO 3166 code `PH` |
| Identifier | PhilSys Card Number (PCN) |
| Native name | PhilSys Card Number (PCN) |
| Example | `1234-5678-9012-3456` (compact form `1234567890123456`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

**Where to find it:** Printed on the front of the PhilID card and the ePhilID, and encoded in its signed QR code.

## Format and validation rules

**Format:** Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

**Rules:** Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/pilipinas-philsys-card-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/pilipinas-philsys-card-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/pilipinas-philsys-card-number-with-specifications/test-vectors.json)
- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`pilipinas-philsys-card-number-c`](pilipinas-philsys-card-number-c/) | [README](pilipinas-philsys-card-number-c/README.md) | [spec](pilipinas-philsys-card-number-c/spec/index.md) |
| C++ | [`pilipinas-philsys-card-number-cpp`](pilipinas-philsys-card-number-cpp/) | [README](pilipinas-philsys-card-number-cpp/README.md) | [spec](pilipinas-philsys-card-number-cpp/spec/index.md) |
| C# | [`pilipinas-philsys-card-number-csharp`](pilipinas-philsys-card-number-csharp/) | [README](pilipinas-philsys-card-number-csharp/README.md) | [spec](pilipinas-philsys-card-number-csharp/spec/index.md) |
| Elixir | [`pilipinas-philsys-card-number-elixir`](pilipinas-philsys-card-number-elixir/) | [README](pilipinas-philsys-card-number-elixir/README.md) | [spec](pilipinas-philsys-card-number-elixir/spec/index.md) |
| Go | [`pilipinas-philsys-card-number-go`](pilipinas-philsys-card-number-go/) | [README](pilipinas-philsys-card-number-go/README.md) | [spec](pilipinas-philsys-card-number-go/spec/index.md) |
| Java | [`pilipinas-philsys-card-number-java`](pilipinas-philsys-card-number-java/) | [README](pilipinas-philsys-card-number-java/README.md) | [spec](pilipinas-philsys-card-number-java/spec/index.md) |
| JavaScript | [`pilipinas-philsys-card-number-javascript`](pilipinas-philsys-card-number-javascript/) | [README](pilipinas-philsys-card-number-javascript/README.md) | [spec](pilipinas-philsys-card-number-javascript/spec/index.md) |
| Kotlin | [`pilipinas-philsys-card-number-kotlin`](pilipinas-philsys-card-number-kotlin/) | [README](pilipinas-philsys-card-number-kotlin/README.md) | [spec](pilipinas-philsys-card-number-kotlin/spec/index.md) |
| PHP | [`pilipinas-philsys-card-number-php`](pilipinas-philsys-card-number-php/) | [README](pilipinas-philsys-card-number-php/README.md) | [spec](pilipinas-philsys-card-number-php/spec/index.md) |
| Python | [`pilipinas-philsys-card-number-python`](pilipinas-philsys-card-number-python/) | [README](pilipinas-philsys-card-number-python/README.md) | [spec](pilipinas-philsys-card-number-python/spec/index.md) |
| Ruby | [`pilipinas-philsys-card-number-ruby`](pilipinas-philsys-card-number-ruby/) | [README](pilipinas-philsys-card-number-ruby/README.md) | [spec](pilipinas-philsys-card-number-ruby/spec/index.md) |
| Rust | [`pilipinas-philsys-card-number-rust`](pilipinas-philsys-card-number-rust/) | [README](pilipinas-philsys-card-number-rust/README.md) | [spec](pilipinas-philsys-card-number-rust/spec/index.md) |
| Swift | [`pilipinas-philsys-card-number-swift`](pilipinas-philsys-card-number-swift/) | [README](pilipinas-philsys-card-number-swift/README.md) | [spec](pilipinas-philsys-card-number-swift/spec/index.md) |
| TypeScript | [`pilipinas-philsys-card-number-typescript`](pilipinas-philsys-card-number-typescript/) | [README](pilipinas-philsys-card-number-typescript/README.md) | [spec](pilipinas-philsys-card-number-typescript/spec/index.md) |
| Zig | [`pilipinas-philsys-card-number-zig`](pilipinas-philsys-card-number-zig/) | [README](pilipinas-philsys-card-number-zig/README.md) | [spec](pilipinas-philsys-card-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
