# National Insurance Number (NINO) (United Kingdom)

Validate the **National Insurance Number (NINO)** of **United Kingdom** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Example | `AB 12 34 56 C` (compact form `AB123456C`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

## Format and validation rules

**Format:** two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

**Rules:** Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](specifications/spec/index.md)
- [Algorithm (pseudocode)](specifications/spec/algorithm.md)
- [Test vectors (JSON)](specifications/test-vectors.json)
- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)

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

This is the repository [`publicprojects-io/united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number),
administered by the `publicprojects-io/united-kingdom-national-insurance-number-maintainers` team. Its hand-written inputs are `identifier.toml` (names,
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
