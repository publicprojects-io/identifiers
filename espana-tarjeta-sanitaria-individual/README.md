# Individual Health Card (TSI) (Spain)

Validate the **Individual Health Card (TSI)** of **Spain** — Tarjeta Sanitaria Individual (TSI) (España) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Individual Health Card (TSI) |
| Native name | Tarjeta Sanitaria Individual (TSI) |
| Example | `BBBB12345678` (compact form `BBBB12345678`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Individual health card issued by the autonomous regional health administrations and INGESA, linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de Salud) and valid throughout Spain's National Health System.

**Where to find it:** Plastic Tarjeta Sanitaria Individual card issued by the regional health service, prescriptions, hospital identity bands, and the Mi Carpeta Ciudadana portal.

## Format and validation rules

**Format:** 8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS code is 16 characters).

**Rules:** Upper-case letters and digits. Each regional health service issues its own layout (the national CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is published, so only the characters and a length of 8 to 16 are checked.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/espana-tarjeta-sanitaria-individual-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/espana-tarjeta-sanitaria-individual-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/espana-tarjeta-sanitaria-individual-with-specifications/test-vectors.json)
- [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`espana-tarjeta-sanitaria-individual-c`](espana-tarjeta-sanitaria-individual-c/) | [README](espana-tarjeta-sanitaria-individual-c/README.md) | [spec](espana-tarjeta-sanitaria-individual-c/spec/index.md) |
| C++ | [`espana-tarjeta-sanitaria-individual-cpp`](espana-tarjeta-sanitaria-individual-cpp/) | [README](espana-tarjeta-sanitaria-individual-cpp/README.md) | [spec](espana-tarjeta-sanitaria-individual-cpp/spec/index.md) |
| C# | [`espana-tarjeta-sanitaria-individual-csharp`](espana-tarjeta-sanitaria-individual-csharp/) | [README](espana-tarjeta-sanitaria-individual-csharp/README.md) | [spec](espana-tarjeta-sanitaria-individual-csharp/spec/index.md) |
| Elixir | [`espana-tarjeta-sanitaria-individual-elixir`](espana-tarjeta-sanitaria-individual-elixir/) | [README](espana-tarjeta-sanitaria-individual-elixir/README.md) | [spec](espana-tarjeta-sanitaria-individual-elixir/spec/index.md) |
| Go | [`espana-tarjeta-sanitaria-individual-go`](espana-tarjeta-sanitaria-individual-go/) | [README](espana-tarjeta-sanitaria-individual-go/README.md) | [spec](espana-tarjeta-sanitaria-individual-go/spec/index.md) |
| Java | [`espana-tarjeta-sanitaria-individual-java`](espana-tarjeta-sanitaria-individual-java/) | [README](espana-tarjeta-sanitaria-individual-java/README.md) | [spec](espana-tarjeta-sanitaria-individual-java/spec/index.md) |
| JavaScript | [`espana-tarjeta-sanitaria-individual-javascript`](espana-tarjeta-sanitaria-individual-javascript/) | [README](espana-tarjeta-sanitaria-individual-javascript/README.md) | [spec](espana-tarjeta-sanitaria-individual-javascript/spec/index.md) |
| Kotlin | [`espana-tarjeta-sanitaria-individual-kotlin`](espana-tarjeta-sanitaria-individual-kotlin/) | [README](espana-tarjeta-sanitaria-individual-kotlin/README.md) | [spec](espana-tarjeta-sanitaria-individual-kotlin/spec/index.md) |
| PHP | [`espana-tarjeta-sanitaria-individual-php`](espana-tarjeta-sanitaria-individual-php/) | [README](espana-tarjeta-sanitaria-individual-php/README.md) | [spec](espana-tarjeta-sanitaria-individual-php/spec/index.md) |
| Python | [`espana-tarjeta-sanitaria-individual-python`](espana-tarjeta-sanitaria-individual-python/) | [README](espana-tarjeta-sanitaria-individual-python/README.md) | [spec](espana-tarjeta-sanitaria-individual-python/spec/index.md) |
| Ruby | [`espana-tarjeta-sanitaria-individual-ruby`](espana-tarjeta-sanitaria-individual-ruby/) | [README](espana-tarjeta-sanitaria-individual-ruby/README.md) | [spec](espana-tarjeta-sanitaria-individual-ruby/spec/index.md) |
| Rust | [`espana-tarjeta-sanitaria-individual-rust`](espana-tarjeta-sanitaria-individual-rust/) | [README](espana-tarjeta-sanitaria-individual-rust/README.md) | [spec](espana-tarjeta-sanitaria-individual-rust/spec/index.md) |
| Swift | [`espana-tarjeta-sanitaria-individual-swift`](espana-tarjeta-sanitaria-individual-swift/) | [README](espana-tarjeta-sanitaria-individual-swift/README.md) | [spec](espana-tarjeta-sanitaria-individual-swift/spec/index.md) |
| TypeScript | [`espana-tarjeta-sanitaria-individual-typescript`](espana-tarjeta-sanitaria-individual-typescript/) | [README](espana-tarjeta-sanitaria-individual-typescript/README.md) | [spec](espana-tarjeta-sanitaria-individual-typescript/spec/index.md) |
| Zig | [`espana-tarjeta-sanitaria-individual-zig`](espana-tarjeta-sanitaria-individual-zig/) | [README](espana-tarjeta-sanitaria-individual-zig/README.md) | [spec](espana-tarjeta-sanitaria-individual-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
