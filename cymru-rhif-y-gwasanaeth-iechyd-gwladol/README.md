# National Health Service (NHS) Number (Wales)

Validate the **National Health Service (NHS) Number** of **Wales** — Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) (Cymru) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Wales (Cymru), ISO 3166 code `GB-CYM` |
| Identifier | National Health Service (NHS) Number |
| Native name | Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) |
| Example | `943 476 5919` (compact form `9434765919`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Ten-digit identifier in 3-3-4 format with a Modulus-11 check digit, shared with England and the Isle of Man and issued at birth or on first registration with a GP.

**Where to find it:** NHS Wales medical card, GP correspondence, prescriptions, hospital appointment letters, and the NHS Wales App.

## Format and validation rules

**Format:** 10 digits in 3-3-4 format with a Modulus-11 check digit (shared with England and the Isle of Man).

**Rules:** Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-specifications/test-vectors.json)
- [NHS number](https://en.wikipedia.org/wiki/NHS_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-c`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-c/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-c/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-c/spec/index.md) |
| C++ | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-cpp`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-cpp/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-cpp/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-cpp/spec/index.md) |
| C# | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-csharp`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-csharp/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-csharp/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-csharp/spec/index.md) |
| Elixir | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-elixir`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-elixir/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-elixir/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-elixir/spec/index.md) |
| Go | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-go`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-go/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-go/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-go/spec/index.md) |
| Java | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-java`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-java/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-java/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-java/spec/index.md) |
| JavaScript | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-javascript`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-javascript/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-javascript/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-javascript/spec/index.md) |
| Kotlin | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-kotlin`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-kotlin/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-kotlin/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-kotlin/spec/index.md) |
| PHP | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-php`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-php/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-php/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-php/spec/index.md) |
| Python | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-python`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-python/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-python/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-python/spec/index.md) |
| Ruby | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-ruby`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-ruby/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-ruby/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-ruby/spec/index.md) |
| Rust | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-rust`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-rust/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-rust/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-rust/spec/index.md) |
| Swift | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-swift`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-swift/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-swift/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-swift/spec/index.md) |
| TypeScript | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-typescript`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-typescript/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-typescript/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-typescript/spec/index.md) |
| Zig | [`cymru-rhif-y-gwasanaeth-iechyd-gwladol-zig`](cymru-rhif-y-gwasanaeth-iechyd-gwladol-zig/) | [README](cymru-rhif-y-gwasanaeth-iechyd-gwladol-zig/README.md) | [spec](cymru-rhif-y-gwasanaeth-iechyd-gwladol-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
