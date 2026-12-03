# Unique Identification Code (CUI) (Guatemala)

Validate the **Unique Identification Code (CUI)** of **Guatemala** — Código Único de Identificación (CUI) (Guatemala) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Guatemala, ISO 3166 code `GT` |
| Identifier | Unique Identification Code (CUI) |
| Native name | Código Único de Identificación (CUI) |
| Example | `2643 13860 0101` (compact form `2643138600101`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

**Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI) issued by RENAP, and given at birth registration.

## Format and validation rules

**Format:** Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

**Rules:** Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the department and the municipality are checked, not the check digit.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/guatemala-codigo-unico-de-identificacion-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/guatemala-codigo-unico-de-identificacion-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/guatemala-codigo-unico-de-identificacion-with-specifications/test-vectors.json)
- [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`guatemala-codigo-unico-de-identificacion-c`](guatemala-codigo-unico-de-identificacion-c/) | [README](guatemala-codigo-unico-de-identificacion-c/README.md) | [spec](guatemala-codigo-unico-de-identificacion-c/spec/index.md) |
| C++ | [`guatemala-codigo-unico-de-identificacion-cpp`](guatemala-codigo-unico-de-identificacion-cpp/) | [README](guatemala-codigo-unico-de-identificacion-cpp/README.md) | [spec](guatemala-codigo-unico-de-identificacion-cpp/spec/index.md) |
| C# | [`guatemala-codigo-unico-de-identificacion-csharp`](guatemala-codigo-unico-de-identificacion-csharp/) | [README](guatemala-codigo-unico-de-identificacion-csharp/README.md) | [spec](guatemala-codigo-unico-de-identificacion-csharp/spec/index.md) |
| Elixir | [`guatemala-codigo-unico-de-identificacion-elixir`](guatemala-codigo-unico-de-identificacion-elixir/) | [README](guatemala-codigo-unico-de-identificacion-elixir/README.md) | [spec](guatemala-codigo-unico-de-identificacion-elixir/spec/index.md) |
| Go | [`guatemala-codigo-unico-de-identificacion-go`](guatemala-codigo-unico-de-identificacion-go/) | [README](guatemala-codigo-unico-de-identificacion-go/README.md) | [spec](guatemala-codigo-unico-de-identificacion-go/spec/index.md) |
| Java | [`guatemala-codigo-unico-de-identificacion-java`](guatemala-codigo-unico-de-identificacion-java/) | [README](guatemala-codigo-unico-de-identificacion-java/README.md) | [spec](guatemala-codigo-unico-de-identificacion-java/spec/index.md) |
| JavaScript | [`guatemala-codigo-unico-de-identificacion-javascript`](guatemala-codigo-unico-de-identificacion-javascript/) | [README](guatemala-codigo-unico-de-identificacion-javascript/README.md) | [spec](guatemala-codigo-unico-de-identificacion-javascript/spec/index.md) |
| Kotlin | [`guatemala-codigo-unico-de-identificacion-kotlin`](guatemala-codigo-unico-de-identificacion-kotlin/) | [README](guatemala-codigo-unico-de-identificacion-kotlin/README.md) | [spec](guatemala-codigo-unico-de-identificacion-kotlin/spec/index.md) |
| PHP | [`guatemala-codigo-unico-de-identificacion-php`](guatemala-codigo-unico-de-identificacion-php/) | [README](guatemala-codigo-unico-de-identificacion-php/README.md) | [spec](guatemala-codigo-unico-de-identificacion-php/spec/index.md) |
| Python | [`guatemala-codigo-unico-de-identificacion-python`](guatemala-codigo-unico-de-identificacion-python/) | [README](guatemala-codigo-unico-de-identificacion-python/README.md) | [spec](guatemala-codigo-unico-de-identificacion-python/spec/index.md) |
| Ruby | [`guatemala-codigo-unico-de-identificacion-ruby`](guatemala-codigo-unico-de-identificacion-ruby/) | [README](guatemala-codigo-unico-de-identificacion-ruby/README.md) | [spec](guatemala-codigo-unico-de-identificacion-ruby/spec/index.md) |
| Rust | [`guatemala-codigo-unico-de-identificacion-rust`](guatemala-codigo-unico-de-identificacion-rust/) | [README](guatemala-codigo-unico-de-identificacion-rust/README.md) | [spec](guatemala-codigo-unico-de-identificacion-rust/spec/index.md) |
| Swift | [`guatemala-codigo-unico-de-identificacion-swift`](guatemala-codigo-unico-de-identificacion-swift/) | [README](guatemala-codigo-unico-de-identificacion-swift/README.md) | [spec](guatemala-codigo-unico-de-identificacion-swift/spec/index.md) |
| TypeScript | [`guatemala-codigo-unico-de-identificacion-typescript`](guatemala-codigo-unico-de-identificacion-typescript/) | [README](guatemala-codigo-unico-de-identificacion-typescript/README.md) | [spec](guatemala-codigo-unico-de-identificacion-typescript/spec/index.md) |
| Zig | [`guatemala-codigo-unico-de-identificacion-zig`](guatemala-codigo-unico-de-identificacion-zig/) | [README](guatemala-codigo-unico-de-identificacion-zig/README.md) | [spec](guatemala-codigo-unico-de-identificacion-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
