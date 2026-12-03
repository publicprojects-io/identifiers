# National Identity Document (DNI) (Peru)

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Example | `10117410-2` (compact form `101174102`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

## Format and validation rules

**Format:** Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Rules:** Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/peru-documento-nacional-de-identidad-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/peru-documento-nacional-de-identidad-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/peru-documento-nacional-de-identidad-with-specifications/test-vectors.json)
- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`peru-documento-nacional-de-identidad-c`](peru-documento-nacional-de-identidad-c/) | [README](peru-documento-nacional-de-identidad-c/README.md) | [spec](peru-documento-nacional-de-identidad-c/spec/index.md) |
| C++ | [`peru-documento-nacional-de-identidad-cpp`](peru-documento-nacional-de-identidad-cpp/) | [README](peru-documento-nacional-de-identidad-cpp/README.md) | [spec](peru-documento-nacional-de-identidad-cpp/spec/index.md) |
| C# | [`peru-documento-nacional-de-identidad-csharp`](peru-documento-nacional-de-identidad-csharp/) | [README](peru-documento-nacional-de-identidad-csharp/README.md) | [spec](peru-documento-nacional-de-identidad-csharp/spec/index.md) |
| Elixir | [`peru-documento-nacional-de-identidad-elixir`](peru-documento-nacional-de-identidad-elixir/) | [README](peru-documento-nacional-de-identidad-elixir/README.md) | [spec](peru-documento-nacional-de-identidad-elixir/spec/index.md) |
| Go | [`peru-documento-nacional-de-identidad-go`](peru-documento-nacional-de-identidad-go/) | [README](peru-documento-nacional-de-identidad-go/README.md) | [spec](peru-documento-nacional-de-identidad-go/spec/index.md) |
| Java | [`peru-documento-nacional-de-identidad-java`](peru-documento-nacional-de-identidad-java/) | [README](peru-documento-nacional-de-identidad-java/README.md) | [spec](peru-documento-nacional-de-identidad-java/spec/index.md) |
| JavaScript | [`peru-documento-nacional-de-identidad-javascript`](peru-documento-nacional-de-identidad-javascript/) | [README](peru-documento-nacional-de-identidad-javascript/README.md) | [spec](peru-documento-nacional-de-identidad-javascript/spec/index.md) |
| Kotlin | [`peru-documento-nacional-de-identidad-kotlin`](peru-documento-nacional-de-identidad-kotlin/) | [README](peru-documento-nacional-de-identidad-kotlin/README.md) | [spec](peru-documento-nacional-de-identidad-kotlin/spec/index.md) |
| PHP | [`peru-documento-nacional-de-identidad-php`](peru-documento-nacional-de-identidad-php/) | [README](peru-documento-nacional-de-identidad-php/README.md) | [spec](peru-documento-nacional-de-identidad-php/spec/index.md) |
| Python | [`peru-documento-nacional-de-identidad-python`](peru-documento-nacional-de-identidad-python/) | [README](peru-documento-nacional-de-identidad-python/README.md) | [spec](peru-documento-nacional-de-identidad-python/spec/index.md) |
| Ruby | [`peru-documento-nacional-de-identidad-ruby`](peru-documento-nacional-de-identidad-ruby/) | [README](peru-documento-nacional-de-identidad-ruby/README.md) | [spec](peru-documento-nacional-de-identidad-ruby/spec/index.md) |
| Rust | [`peru-documento-nacional-de-identidad-rust`](peru-documento-nacional-de-identidad-rust/) | [README](peru-documento-nacional-de-identidad-rust/README.md) | [spec](peru-documento-nacional-de-identidad-rust/spec/index.md) |
| Swift | [`peru-documento-nacional-de-identidad-swift`](peru-documento-nacional-de-identidad-swift/) | [README](peru-documento-nacional-de-identidad-swift/README.md) | [spec](peru-documento-nacional-de-identidad-swift/spec/index.md) |
| TypeScript | [`peru-documento-nacional-de-identidad-typescript`](peru-documento-nacional-de-identidad-typescript/) | [README](peru-documento-nacional-de-identidad-typescript/README.md) | [spec](peru-documento-nacional-de-identidad-typescript/spec/index.md) |
| Zig | [`peru-documento-nacional-de-identidad-zig`](peru-documento-nacional-de-identidad-zig/) | [README](peru-documento-nacional-de-identidad-zig/README.md) | [spec](peru-documento-nacional-de-identidad-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
