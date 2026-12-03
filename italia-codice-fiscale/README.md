# Italian Fiscal Code (CF) (Italy)

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Example | `RSSMRA85T10A562S` (compact form `RSSMRA85T10A562S`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

## Format and validation rules

**Format:** 16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

**Rules:** Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/italia-codice-fiscale-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/italia-codice-fiscale-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/italia-codice-fiscale-with-specifications/test-vectors.json)
- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`italia-codice-fiscale-c`](italia-codice-fiscale-c/) | [README](italia-codice-fiscale-c/README.md) | [spec](italia-codice-fiscale-c/spec/index.md) |
| C++ | [`italia-codice-fiscale-cpp`](italia-codice-fiscale-cpp/) | [README](italia-codice-fiscale-cpp/README.md) | [spec](italia-codice-fiscale-cpp/spec/index.md) |
| C# | [`italia-codice-fiscale-csharp`](italia-codice-fiscale-csharp/) | [README](italia-codice-fiscale-csharp/README.md) | [spec](italia-codice-fiscale-csharp/spec/index.md) |
| Elixir | [`italia-codice-fiscale-elixir`](italia-codice-fiscale-elixir/) | [README](italia-codice-fiscale-elixir/README.md) | [spec](italia-codice-fiscale-elixir/spec/index.md) |
| Go | [`italia-codice-fiscale-go`](italia-codice-fiscale-go/) | [README](italia-codice-fiscale-go/README.md) | [spec](italia-codice-fiscale-go/spec/index.md) |
| Java | [`italia-codice-fiscale-java`](italia-codice-fiscale-java/) | [README](italia-codice-fiscale-java/README.md) | [spec](italia-codice-fiscale-java/spec/index.md) |
| JavaScript | [`italia-codice-fiscale-javascript`](italia-codice-fiscale-javascript/) | [README](italia-codice-fiscale-javascript/README.md) | [spec](italia-codice-fiscale-javascript/spec/index.md) |
| Kotlin | [`italia-codice-fiscale-kotlin`](italia-codice-fiscale-kotlin/) | [README](italia-codice-fiscale-kotlin/README.md) | [spec](italia-codice-fiscale-kotlin/spec/index.md) |
| PHP | [`italia-codice-fiscale-php`](italia-codice-fiscale-php/) | [README](italia-codice-fiscale-php/README.md) | [spec](italia-codice-fiscale-php/spec/index.md) |
| Python | [`italia-codice-fiscale-python`](italia-codice-fiscale-python/) | [README](italia-codice-fiscale-python/README.md) | [spec](italia-codice-fiscale-python/spec/index.md) |
| Ruby | [`italia-codice-fiscale-ruby`](italia-codice-fiscale-ruby/) | [README](italia-codice-fiscale-ruby/README.md) | [spec](italia-codice-fiscale-ruby/spec/index.md) |
| Rust | [`italia-codice-fiscale-rust`](italia-codice-fiscale-rust/) | [README](italia-codice-fiscale-rust/README.md) | [spec](italia-codice-fiscale-rust/spec/index.md) |
| Swift | [`italia-codice-fiscale-swift`](italia-codice-fiscale-swift/) | [README](italia-codice-fiscale-swift/README.md) | [spec](italia-codice-fiscale-swift/spec/index.md) |
| TypeScript | [`italia-codice-fiscale-typescript`](italia-codice-fiscale-typescript/) | [README](italia-codice-fiscale-typescript/README.md) | [spec](italia-codice-fiscale-typescript/spec/index.md) |
| Zig | [`italia-codice-fiscale-zig`](italia-codice-fiscale-zig/) | [README](italia-codice-fiscale-zig/README.md) | [spec](italia-codice-fiscale-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
