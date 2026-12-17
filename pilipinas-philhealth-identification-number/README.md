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

- [Language-neutral specification](specifications/spec/index.md)
- [Algorithm (pseudocode)](specifications/spec/algorithm.md)
- [Test vectors (JSON)](specifications/test-vectors.json)
- [PhilHealth](https://en.wikipedia.org/wiki/PhilHealth)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`implementations/c/`](implementations/c/) | [README](implementations/c/README.md) | [spec](implementations/c/spec/index.md) |
| C++ | [`implementations/cpp/`](implementations/cpp/) | [README](implementations/cpp/README.md) | [spec](implementations/cpp/spec/index.md) |
| C# | [`implementations/csharp/`](implementations/csharp/) | [README](implementations/csharp/README.md) | [spec](implementations/csharp/spec/index.md) |
| Elixir | [`implementations/elixir/`](implementations/elixir/) | [README](implementations/elixir/README.md) | [spec](implementations/elixir/spec/index.md) |
| Go | [`implementations/go/`](implementations/go/) | [README](implementations/go/README.md) | [spec](implementations/go/spec/index.md) |
| Java | [`implementations/java/`](implementations/java/) | [README](implementations/java/README.md) | [spec](implementations/java/spec/index.md) |
| JavaScript | [`implementations/javascript/`](implementations/javascript/) | [README](implementations/javascript/README.md) | [spec](implementations/javascript/spec/index.md) |
| Kotlin | [`implementations/kotlin/`](implementations/kotlin/) | [README](implementations/kotlin/README.md) | [spec](implementations/kotlin/spec/index.md) |
| PHP | [`implementations/php/`](implementations/php/) | [README](implementations/php/README.md) | [spec](implementations/php/spec/index.md) |
| Python | [`implementations/python/`](implementations/python/) | [README](implementations/python/README.md) | [spec](implementations/python/spec/index.md) |
| Ruby | [`implementations/ruby/`](implementations/ruby/) | [README](implementations/ruby/README.md) | [spec](implementations/ruby/spec/index.md) |
| Rust | [`implementations/rust/`](implementations/rust/) | [README](implementations/rust/README.md) | [spec](implementations/rust/spec/index.md) |
| Swift | [`implementations/swift/`](implementations/swift/) | [README](implementations/swift/README.md) | [spec](implementations/swift/spec/index.md) |
| TypeScript | [`implementations/typescript/`](implementations/typescript/) | [README](implementations/typescript/README.md) | [spec](implementations/typescript/spec/index.md) |
| Zig | [`implementations/zig/`](implementations/zig/) | [README](implementations/zig/README.md) | [spec](implementations/zig/spec/index.md) |

## Repository and ownership

This is the repository [`publicprojects-io/pilipinas-philhealth-identification-number`](https://github.com/publicprojects-io/pilipinas-philhealth-identification-number),
administered by the `publicprojects-io/pilipinas-philhealth-identification-number-maintainers` team. Its hand-written inputs are `identifier.toml` (names,
description, references and worked vectors) and `defs/` (the validator in each language and the
specification's algorithm fragment); everything else is generated from them by the shared
generator in [`publicprojects-io/identifiers`](https://github.com/publicprojects-io/identifiers).
Change the inputs, regenerate, and every package and the specification change together.

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
