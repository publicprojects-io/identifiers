# Taxpayer Identification Number (VOEN) (Azerbaijan)

Validate the **Taxpayer Identification Number (VOEN)** of **Azerbaijan** — Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) (Azərbaycan) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Azerbaijan (Azərbaycan), ISO 3166 code `AZ` |
| Identifier | Taxpayer Identification Number (VOEN) |
| Native name | Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) |
| Example | `1400057421` (compact form `1400057421`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

**Where to find it:** Printed on the taxpayer registration certificate and on invoices, and searchable in the State Tax Service taxpayer register.

## Format and validation rules

**Format:** Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

**Rules:** Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-c`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-c/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-c/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-c/spec/index.md) |
| C++ | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-cpp`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-cpp/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-cpp/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-cpp/spec/index.md) |
| C# | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-csharp`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-csharp/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-csharp/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-csharp/spec/index.md) |
| Elixir | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-elixir`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-elixir/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-elixir/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-elixir/spec/index.md) |
| Go | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-go`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-go/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-go/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-go/spec/index.md) |
| Java | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-java`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-java/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-java/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-java/spec/index.md) |
| JavaScript | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-javascript`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-javascript/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-javascript/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-javascript/spec/index.md) |
| Kotlin | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-kotlin`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-kotlin/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-kotlin/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-kotlin/spec/index.md) |
| PHP | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-php`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-php/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-php/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-php/spec/index.md) |
| Python | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-python`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-python/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-python/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-python/spec/index.md) |
| Ruby | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-ruby`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-ruby/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-ruby/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-ruby/spec/index.md) |
| Rust | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-rust`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-rust/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-rust/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-rust/spec/index.md) |
| Swift | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-swift`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-swift/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-swift/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-swift/spec/index.md) |
| TypeScript | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-typescript`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-typescript/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-typescript/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-typescript/spec/index.md) |
| Zig | [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-zig`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-zig/) | [README](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-zig/README.md) | [spec](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
