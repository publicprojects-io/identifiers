# PhilHealth Identification Number (PIN) (Philippines)

Validate the **PhilHealth Identification Number (PIN)** of **Philippines** — PhilHealth Identification Number (PIN) (Pilipinas) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Philippines (Pilipinas), ISO 3166 code `PH` |
| Identifier | PhilHealth Identification Number (PIN) |
| Native name | PhilHealth Identification Number (PIN) |
| Example | `12-345678901-2` (compact form `123456789012`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit algorithm; correctness is confirmed against PhilHealth's own membership records.

**Where to find it:** Printed on the PhilHealth Member Data Record (MDR) and ID card, and shown in the PhilHealth mobile app and online member portal.

## Format and validation rules

**Format:** Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit algorithm; correctness is confirmed against PhilHealth's own membership records.

**Rules:** Twelve digits. PhilHealth publishes no check-digit algorithm; a number is confirmed only against its membership records.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/pilipinas-philhealth-identification-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/pilipinas-philhealth-identification-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/pilipinas-philhealth-identification-number-with-specifications/test-vectors.json)
- [PhilHealth](https://en.wikipedia.org/wiki/PhilHealth)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`pilipinas-philhealth-identification-number-c`](pilipinas-philhealth-identification-number-c/) | [README](pilipinas-philhealth-identification-number-c/README.md) | [spec](pilipinas-philhealth-identification-number-c/spec/index.md) |
| C++ | [`pilipinas-philhealth-identification-number-cpp`](pilipinas-philhealth-identification-number-cpp/) | [README](pilipinas-philhealth-identification-number-cpp/README.md) | [spec](pilipinas-philhealth-identification-number-cpp/spec/index.md) |
| C# | [`pilipinas-philhealth-identification-number-csharp`](pilipinas-philhealth-identification-number-csharp/) | [README](pilipinas-philhealth-identification-number-csharp/README.md) | [spec](pilipinas-philhealth-identification-number-csharp/spec/index.md) |
| Elixir | [`pilipinas-philhealth-identification-number-elixir`](pilipinas-philhealth-identification-number-elixir/) | [README](pilipinas-philhealth-identification-number-elixir/README.md) | [spec](pilipinas-philhealth-identification-number-elixir/spec/index.md) |
| Go | [`pilipinas-philhealth-identification-number-go`](pilipinas-philhealth-identification-number-go/) | [README](pilipinas-philhealth-identification-number-go/README.md) | [spec](pilipinas-philhealth-identification-number-go/spec/index.md) |
| Java | [`pilipinas-philhealth-identification-number-java`](pilipinas-philhealth-identification-number-java/) | [README](pilipinas-philhealth-identification-number-java/README.md) | [spec](pilipinas-philhealth-identification-number-java/spec/index.md) |
| JavaScript | [`pilipinas-philhealth-identification-number-javascript`](pilipinas-philhealth-identification-number-javascript/) | [README](pilipinas-philhealth-identification-number-javascript/README.md) | [spec](pilipinas-philhealth-identification-number-javascript/spec/index.md) |
| Kotlin | [`pilipinas-philhealth-identification-number-kotlin`](pilipinas-philhealth-identification-number-kotlin/) | [README](pilipinas-philhealth-identification-number-kotlin/README.md) | [spec](pilipinas-philhealth-identification-number-kotlin/spec/index.md) |
| PHP | [`pilipinas-philhealth-identification-number-php`](pilipinas-philhealth-identification-number-php/) | [README](pilipinas-philhealth-identification-number-php/README.md) | [spec](pilipinas-philhealth-identification-number-php/spec/index.md) |
| Python | [`pilipinas-philhealth-identification-number-python`](pilipinas-philhealth-identification-number-python/) | [README](pilipinas-philhealth-identification-number-python/README.md) | [spec](pilipinas-philhealth-identification-number-python/spec/index.md) |
| Ruby | [`pilipinas-philhealth-identification-number-ruby`](pilipinas-philhealth-identification-number-ruby/) | [README](pilipinas-philhealth-identification-number-ruby/README.md) | [spec](pilipinas-philhealth-identification-number-ruby/spec/index.md) |
| Rust | [`pilipinas-philhealth-identification-number-rust`](pilipinas-philhealth-identification-number-rust/) | [README](pilipinas-philhealth-identification-number-rust/README.md) | [spec](pilipinas-philhealth-identification-number-rust/spec/index.md) |
| Swift | [`pilipinas-philhealth-identification-number-swift`](pilipinas-philhealth-identification-number-swift/) | [README](pilipinas-philhealth-identification-number-swift/README.md) | [spec](pilipinas-philhealth-identification-number-swift/spec/index.md) |
| TypeScript | [`pilipinas-philhealth-identification-number-typescript`](pilipinas-philhealth-identification-number-typescript/) | [README](pilipinas-philhealth-identification-number-typescript/README.md) | [spec](pilipinas-philhealth-identification-number-typescript/spec/index.md) |
| Zig | [`pilipinas-philhealth-identification-number-zig`](pilipinas-philhealth-identification-number-zig/) | [README](pilipinas-philhealth-identification-number-zig/README.md) | [spec](pilipinas-philhealth-identification-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
