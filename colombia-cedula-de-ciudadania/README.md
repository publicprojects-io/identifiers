# Citizenship Card Number (Colombia)

Validate the **Citizenship Card Number** of **Colombia** — Cédula de Ciudadanía (Colombia) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Colombia, ISO 3166 code `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Example | `1.020.304.050` (compact form `1020304050`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

**Where to find it:** Printed on the Cédula de Ciudadanía issued by the Registraduría Nacional del Estado Civil, and asked for by EPS health-insurance providers, banks and government services.

## Format and validation rules

**Format:** Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

**Rules:** Six to ten digits, usually written with dots as thousands separators. There is no check digit.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/colombia-cedula-de-ciudadania-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/colombia-cedula-de-ciudadania-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/colombia-cedula-de-ciudadania-with-specifications/test-vectors.json)
- [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`colombia-cedula-de-ciudadania-c`](colombia-cedula-de-ciudadania-c/) | [README](colombia-cedula-de-ciudadania-c/README.md) | [spec](colombia-cedula-de-ciudadania-c/spec/index.md) |
| C++ | [`colombia-cedula-de-ciudadania-cpp`](colombia-cedula-de-ciudadania-cpp/) | [README](colombia-cedula-de-ciudadania-cpp/README.md) | [spec](colombia-cedula-de-ciudadania-cpp/spec/index.md) |
| C# | [`colombia-cedula-de-ciudadania-csharp`](colombia-cedula-de-ciudadania-csharp/) | [README](colombia-cedula-de-ciudadania-csharp/README.md) | [spec](colombia-cedula-de-ciudadania-csharp/spec/index.md) |
| Elixir | [`colombia-cedula-de-ciudadania-elixir`](colombia-cedula-de-ciudadania-elixir/) | [README](colombia-cedula-de-ciudadania-elixir/README.md) | [spec](colombia-cedula-de-ciudadania-elixir/spec/index.md) |
| Go | [`colombia-cedula-de-ciudadania-go`](colombia-cedula-de-ciudadania-go/) | [README](colombia-cedula-de-ciudadania-go/README.md) | [spec](colombia-cedula-de-ciudadania-go/spec/index.md) |
| Java | [`colombia-cedula-de-ciudadania-java`](colombia-cedula-de-ciudadania-java/) | [README](colombia-cedula-de-ciudadania-java/README.md) | [spec](colombia-cedula-de-ciudadania-java/spec/index.md) |
| JavaScript | [`colombia-cedula-de-ciudadania-javascript`](colombia-cedula-de-ciudadania-javascript/) | [README](colombia-cedula-de-ciudadania-javascript/README.md) | [spec](colombia-cedula-de-ciudadania-javascript/spec/index.md) |
| Kotlin | [`colombia-cedula-de-ciudadania-kotlin`](colombia-cedula-de-ciudadania-kotlin/) | [README](colombia-cedula-de-ciudadania-kotlin/README.md) | [spec](colombia-cedula-de-ciudadania-kotlin/spec/index.md) |
| PHP | [`colombia-cedula-de-ciudadania-php`](colombia-cedula-de-ciudadania-php/) | [README](colombia-cedula-de-ciudadania-php/README.md) | [spec](colombia-cedula-de-ciudadania-php/spec/index.md) |
| Python | [`colombia-cedula-de-ciudadania-python`](colombia-cedula-de-ciudadania-python/) | [README](colombia-cedula-de-ciudadania-python/README.md) | [spec](colombia-cedula-de-ciudadania-python/spec/index.md) |
| Ruby | [`colombia-cedula-de-ciudadania-ruby`](colombia-cedula-de-ciudadania-ruby/) | [README](colombia-cedula-de-ciudadania-ruby/README.md) | [spec](colombia-cedula-de-ciudadania-ruby/spec/index.md) |
| Rust | [`colombia-cedula-de-ciudadania-rust`](colombia-cedula-de-ciudadania-rust/) | [README](colombia-cedula-de-ciudadania-rust/README.md) | [spec](colombia-cedula-de-ciudadania-rust/spec/index.md) |
| Swift | [`colombia-cedula-de-ciudadania-swift`](colombia-cedula-de-ciudadania-swift/) | [README](colombia-cedula-de-ciudadania-swift/README.md) | [spec](colombia-cedula-de-ciudadania-swift/spec/index.md) |
| TypeScript | [`colombia-cedula-de-ciudadania-typescript`](colombia-cedula-de-ciudadania-typescript/) | [README](colombia-cedula-de-ciudadania-typescript/README.md) | [spec](colombia-cedula-de-ciudadania-typescript/spec/index.md) |
| Zig | [`colombia-cedula-de-ciudadania-zig`](colombia-cedula-de-ciudadania-zig/) | [README](colombia-cedula-de-ciudadania-zig/README.md) | [spec](colombia-cedula-de-ciudadania-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
