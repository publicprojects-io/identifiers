# Personal Number (Georgia)

Validate the **Personal Number** of **Georgia** — პირადი ნომერი (Piradi nomeri) (საქართველო (Sakartvelo)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Georgia (საქართველო (Sakartvelo)), ISO 3166 code `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
| Example | `01001012345` (compact form `01001012345`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

**Where to find it:** Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

## Format and validation rules

**Format:** Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

**Rules:** Eleven digits, the personal number: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and the digits are checked.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/sakartvelo-piradi-nomeri-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/sakartvelo-piradi-nomeri-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/sakartvelo-piradi-nomeri-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`sakartvelo-piradi-nomeri-c`](sakartvelo-piradi-nomeri-c/) | [README](sakartvelo-piradi-nomeri-c/README.md) | [spec](sakartvelo-piradi-nomeri-c/spec/index.md) |
| C++ | [`sakartvelo-piradi-nomeri-cpp`](sakartvelo-piradi-nomeri-cpp/) | [README](sakartvelo-piradi-nomeri-cpp/README.md) | [spec](sakartvelo-piradi-nomeri-cpp/spec/index.md) |
| C# | [`sakartvelo-piradi-nomeri-csharp`](sakartvelo-piradi-nomeri-csharp/) | [README](sakartvelo-piradi-nomeri-csharp/README.md) | [spec](sakartvelo-piradi-nomeri-csharp/spec/index.md) |
| Elixir | [`sakartvelo-piradi-nomeri-elixir`](sakartvelo-piradi-nomeri-elixir/) | [README](sakartvelo-piradi-nomeri-elixir/README.md) | [spec](sakartvelo-piradi-nomeri-elixir/spec/index.md) |
| Go | [`sakartvelo-piradi-nomeri-go`](sakartvelo-piradi-nomeri-go/) | [README](sakartvelo-piradi-nomeri-go/README.md) | [spec](sakartvelo-piradi-nomeri-go/spec/index.md) |
| Java | [`sakartvelo-piradi-nomeri-java`](sakartvelo-piradi-nomeri-java/) | [README](sakartvelo-piradi-nomeri-java/README.md) | [spec](sakartvelo-piradi-nomeri-java/spec/index.md) |
| JavaScript | [`sakartvelo-piradi-nomeri-javascript`](sakartvelo-piradi-nomeri-javascript/) | [README](sakartvelo-piradi-nomeri-javascript/README.md) | [spec](sakartvelo-piradi-nomeri-javascript/spec/index.md) |
| Kotlin | [`sakartvelo-piradi-nomeri-kotlin`](sakartvelo-piradi-nomeri-kotlin/) | [README](sakartvelo-piradi-nomeri-kotlin/README.md) | [spec](sakartvelo-piradi-nomeri-kotlin/spec/index.md) |
| PHP | [`sakartvelo-piradi-nomeri-php`](sakartvelo-piradi-nomeri-php/) | [README](sakartvelo-piradi-nomeri-php/README.md) | [spec](sakartvelo-piradi-nomeri-php/spec/index.md) |
| Python | [`sakartvelo-piradi-nomeri-python`](sakartvelo-piradi-nomeri-python/) | [README](sakartvelo-piradi-nomeri-python/README.md) | [spec](sakartvelo-piradi-nomeri-python/spec/index.md) |
| Ruby | [`sakartvelo-piradi-nomeri-ruby`](sakartvelo-piradi-nomeri-ruby/) | [README](sakartvelo-piradi-nomeri-ruby/README.md) | [spec](sakartvelo-piradi-nomeri-ruby/spec/index.md) |
| Rust | [`sakartvelo-piradi-nomeri-rust`](sakartvelo-piradi-nomeri-rust/) | [README](sakartvelo-piradi-nomeri-rust/README.md) | [spec](sakartvelo-piradi-nomeri-rust/spec/index.md) |
| Swift | [`sakartvelo-piradi-nomeri-swift`](sakartvelo-piradi-nomeri-swift/) | [README](sakartvelo-piradi-nomeri-swift/README.md) | [spec](sakartvelo-piradi-nomeri-swift/spec/index.md) |
| TypeScript | [`sakartvelo-piradi-nomeri-typescript`](sakartvelo-piradi-nomeri-typescript/) | [README](sakartvelo-piradi-nomeri-typescript/README.md) | [spec](sakartvelo-piradi-nomeri-typescript/spec/index.md) |
| Zig | [`sakartvelo-piradi-nomeri-zig`](sakartvelo-piradi-nomeri-zig/) | [README](sakartvelo-piradi-nomeri-zig/README.md) | [spec](sakartvelo-piradi-nomeri-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
