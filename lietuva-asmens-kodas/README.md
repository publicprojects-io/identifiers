# Personal Code (Lithuania)

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Example | `33309240064` (compact form `33309240064`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

## Format and validation rules

**Format:** 11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

**Rules:** Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/lietuva-asmens-kodas-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/lietuva-asmens-kodas-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/lietuva-asmens-kodas-with-specifications/test-vectors.json)
- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`lietuva-asmens-kodas-c`](lietuva-asmens-kodas-c/) | [README](lietuva-asmens-kodas-c/README.md) | [spec](lietuva-asmens-kodas-c/spec/index.md) |
| C++ | [`lietuva-asmens-kodas-cpp`](lietuva-asmens-kodas-cpp/) | [README](lietuva-asmens-kodas-cpp/README.md) | [spec](lietuva-asmens-kodas-cpp/spec/index.md) |
| C# | [`lietuva-asmens-kodas-csharp`](lietuva-asmens-kodas-csharp/) | [README](lietuva-asmens-kodas-csharp/README.md) | [spec](lietuva-asmens-kodas-csharp/spec/index.md) |
| Elixir | [`lietuva-asmens-kodas-elixir`](lietuva-asmens-kodas-elixir/) | [README](lietuva-asmens-kodas-elixir/README.md) | [spec](lietuva-asmens-kodas-elixir/spec/index.md) |
| Go | [`lietuva-asmens-kodas-go`](lietuva-asmens-kodas-go/) | [README](lietuva-asmens-kodas-go/README.md) | [spec](lietuva-asmens-kodas-go/spec/index.md) |
| Java | [`lietuva-asmens-kodas-java`](lietuva-asmens-kodas-java/) | [README](lietuva-asmens-kodas-java/README.md) | [spec](lietuva-asmens-kodas-java/spec/index.md) |
| JavaScript | [`lietuva-asmens-kodas-javascript`](lietuva-asmens-kodas-javascript/) | [README](lietuva-asmens-kodas-javascript/README.md) | [spec](lietuva-asmens-kodas-javascript/spec/index.md) |
| Kotlin | [`lietuva-asmens-kodas-kotlin`](lietuva-asmens-kodas-kotlin/) | [README](lietuva-asmens-kodas-kotlin/README.md) | [spec](lietuva-asmens-kodas-kotlin/spec/index.md) |
| PHP | [`lietuva-asmens-kodas-php`](lietuva-asmens-kodas-php/) | [README](lietuva-asmens-kodas-php/README.md) | [spec](lietuva-asmens-kodas-php/spec/index.md) |
| Python | [`lietuva-asmens-kodas-python`](lietuva-asmens-kodas-python/) | [README](lietuva-asmens-kodas-python/README.md) | [spec](lietuva-asmens-kodas-python/spec/index.md) |
| Ruby | [`lietuva-asmens-kodas-ruby`](lietuva-asmens-kodas-ruby/) | [README](lietuva-asmens-kodas-ruby/README.md) | [spec](lietuva-asmens-kodas-ruby/spec/index.md) |
| Rust | [`lietuva-asmens-kodas-rust`](lietuva-asmens-kodas-rust/) | [README](lietuva-asmens-kodas-rust/README.md) | [spec](lietuva-asmens-kodas-rust/spec/index.md) |
| Swift | [`lietuva-asmens-kodas-swift`](lietuva-asmens-kodas-swift/) | [README](lietuva-asmens-kodas-swift/README.md) | [spec](lietuva-asmens-kodas-swift/spec/index.md) |
| TypeScript | [`lietuva-asmens-kodas-typescript`](lietuva-asmens-kodas-typescript/) | [README](lietuva-asmens-kodas-typescript/README.md) | [spec](lietuva-asmens-kodas-typescript/spec/index.md) |
| Zig | [`lietuva-asmens-kodas-zig`](lietuva-asmens-kodas-zig/) | [README](lietuva-asmens-kodas-zig/README.md) | [spec](lietuva-asmens-kodas-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
