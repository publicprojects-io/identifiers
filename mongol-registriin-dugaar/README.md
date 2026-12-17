# Civil Registration Number (Mongolia)

Validate the **Civil Registration Number** of **Mongolia** — Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Example | `УБ90010112` (compact form `УБ90010112`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date` |

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Where to find it:** Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

## Format and validation rules

**Format:** Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Rules:** Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](specifications/spec/index.md)
- [Algorithm (pseudocode)](specifications/spec/algorithm.md)
- [Test vectors (JSON)](specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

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

This is the repository [`publicprojects-io/mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar),
administered by the `publicprojects-io/mongol-registriin-dugaar-maintainers` team. Its hand-written inputs are `identifier.toml` (names,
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
