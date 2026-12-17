# National Number (Libya)

Validate the **National Number** of **Libya** — الرقم الوطني (al-Raqm al-Waṭanī) (ليبيا (Lībiyā)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Libya (ليبيا (Lībiyā)), ISO 3166 code `LY` |
| Identifier | National Number |
| Native name | الرقم الوطني (al-Raqm al-Waṭanī) |
| Example | `119800012345` (compact form `119800012345`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

**Where to find it:** Printed on the family book, birth certificate and passport, and asked for by salary, banking and civil registry services.

## Format and validation rules

**Format:** Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

**Rules:** Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/libya-al-raqm-al-watani-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/libya-al-raqm-al-watani-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/libya-al-raqm-al-watani-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`libya-al-raqm-al-watani-c`](libya-al-raqm-al-watani-c/) | [README](libya-al-raqm-al-watani-c/README.md) | [spec](libya-al-raqm-al-watani-c/spec/index.md) |
| C++ | [`libya-al-raqm-al-watani-cpp`](libya-al-raqm-al-watani-cpp/) | [README](libya-al-raqm-al-watani-cpp/README.md) | [spec](libya-al-raqm-al-watani-cpp/spec/index.md) |
| C# | [`libya-al-raqm-al-watani-csharp`](libya-al-raqm-al-watani-csharp/) | [README](libya-al-raqm-al-watani-csharp/README.md) | [spec](libya-al-raqm-al-watani-csharp/spec/index.md) |
| Elixir | [`libya-al-raqm-al-watani-elixir`](libya-al-raqm-al-watani-elixir/) | [README](libya-al-raqm-al-watani-elixir/README.md) | [spec](libya-al-raqm-al-watani-elixir/spec/index.md) |
| Go | [`libya-al-raqm-al-watani-go`](libya-al-raqm-al-watani-go/) | [README](libya-al-raqm-al-watani-go/README.md) | [spec](libya-al-raqm-al-watani-go/spec/index.md) |
| Java | [`libya-al-raqm-al-watani-java`](libya-al-raqm-al-watani-java/) | [README](libya-al-raqm-al-watani-java/README.md) | [spec](libya-al-raqm-al-watani-java/spec/index.md) |
| JavaScript | [`libya-al-raqm-al-watani-javascript`](libya-al-raqm-al-watani-javascript/) | [README](libya-al-raqm-al-watani-javascript/README.md) | [spec](libya-al-raqm-al-watani-javascript/spec/index.md) |
| Kotlin | [`libya-al-raqm-al-watani-kotlin`](libya-al-raqm-al-watani-kotlin/) | [README](libya-al-raqm-al-watani-kotlin/README.md) | [spec](libya-al-raqm-al-watani-kotlin/spec/index.md) |
| PHP | [`libya-al-raqm-al-watani-php`](libya-al-raqm-al-watani-php/) | [README](libya-al-raqm-al-watani-php/README.md) | [spec](libya-al-raqm-al-watani-php/spec/index.md) |
| Python | [`libya-al-raqm-al-watani-python`](libya-al-raqm-al-watani-python/) | [README](libya-al-raqm-al-watani-python/README.md) | [spec](libya-al-raqm-al-watani-python/spec/index.md) |
| Ruby | [`libya-al-raqm-al-watani-ruby`](libya-al-raqm-al-watani-ruby/) | [README](libya-al-raqm-al-watani-ruby/README.md) | [spec](libya-al-raqm-al-watani-ruby/spec/index.md) |
| Rust | [`libya-al-raqm-al-watani-rust`](libya-al-raqm-al-watani-rust/) | [README](libya-al-raqm-al-watani-rust/README.md) | [spec](libya-al-raqm-al-watani-rust/spec/index.md) |
| Swift | [`libya-al-raqm-al-watani-swift`](libya-al-raqm-al-watani-swift/) | [README](libya-al-raqm-al-watani-swift/README.md) | [spec](libya-al-raqm-al-watani-swift/spec/index.md) |
| TypeScript | [`libya-al-raqm-al-watani-typescript`](libya-al-raqm-al-watani-typescript/) | [README](libya-al-raqm-al-watani-typescript/README.md) | [spec](libya-al-raqm-al-watani-typescript/spec/index.md) |
| Zig | [`libya-al-raqm-al-watani-zig`](libya-al-raqm-al-watani-zig/) | [README](libya-al-raqm-al-watani-zig/README.md) | [spec](libya-al-raqm-al-watani-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
