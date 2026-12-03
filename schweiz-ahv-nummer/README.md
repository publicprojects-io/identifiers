# Swiss Social Security Number (AHV/AVS Number) (Switzerland)

Validate the **Swiss Social Security Number (AHV/AVS Number)** of **Switzerland** — AHV-Nummer / Numéro AVS (Schweiz / Suisse / Svizzera) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
| Example | `756.9217.0769.85` (compact form `7569217076985`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

**Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

## Format and validation rules

**Format:** Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

**Rules:** Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/schweiz-ahv-nummer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/schweiz-ahv-nummer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/schweiz-ahv-nummer-with-specifications/test-vectors.json)
- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`schweiz-ahv-nummer-c`](schweiz-ahv-nummer-c/) | [README](schweiz-ahv-nummer-c/README.md) | [spec](schweiz-ahv-nummer-c/spec/index.md) |
| C++ | [`schweiz-ahv-nummer-cpp`](schweiz-ahv-nummer-cpp/) | [README](schweiz-ahv-nummer-cpp/README.md) | [spec](schweiz-ahv-nummer-cpp/spec/index.md) |
| C# | [`schweiz-ahv-nummer-csharp`](schweiz-ahv-nummer-csharp/) | [README](schweiz-ahv-nummer-csharp/README.md) | [spec](schweiz-ahv-nummer-csharp/spec/index.md) |
| Elixir | [`schweiz-ahv-nummer-elixir`](schweiz-ahv-nummer-elixir/) | [README](schweiz-ahv-nummer-elixir/README.md) | [spec](schweiz-ahv-nummer-elixir/spec/index.md) |
| Go | [`schweiz-ahv-nummer-go`](schweiz-ahv-nummer-go/) | [README](schweiz-ahv-nummer-go/README.md) | [spec](schweiz-ahv-nummer-go/spec/index.md) |
| Java | [`schweiz-ahv-nummer-java`](schweiz-ahv-nummer-java/) | [README](schweiz-ahv-nummer-java/README.md) | [spec](schweiz-ahv-nummer-java/spec/index.md) |
| JavaScript | [`schweiz-ahv-nummer-javascript`](schweiz-ahv-nummer-javascript/) | [README](schweiz-ahv-nummer-javascript/README.md) | [spec](schweiz-ahv-nummer-javascript/spec/index.md) |
| Kotlin | [`schweiz-ahv-nummer-kotlin`](schweiz-ahv-nummer-kotlin/) | [README](schweiz-ahv-nummer-kotlin/README.md) | [spec](schweiz-ahv-nummer-kotlin/spec/index.md) |
| PHP | [`schweiz-ahv-nummer-php`](schweiz-ahv-nummer-php/) | [README](schweiz-ahv-nummer-php/README.md) | [spec](schweiz-ahv-nummer-php/spec/index.md) |
| Python | [`schweiz-ahv-nummer-python`](schweiz-ahv-nummer-python/) | [README](schweiz-ahv-nummer-python/README.md) | [spec](schweiz-ahv-nummer-python/spec/index.md) |
| Ruby | [`schweiz-ahv-nummer-ruby`](schweiz-ahv-nummer-ruby/) | [README](schweiz-ahv-nummer-ruby/README.md) | [spec](schweiz-ahv-nummer-ruby/spec/index.md) |
| Rust | [`schweiz-ahv-nummer-rust`](schweiz-ahv-nummer-rust/) | [README](schweiz-ahv-nummer-rust/README.md) | [spec](schweiz-ahv-nummer-rust/spec/index.md) |
| Swift | [`schweiz-ahv-nummer-swift`](schweiz-ahv-nummer-swift/) | [README](schweiz-ahv-nummer-swift/README.md) | [spec](schweiz-ahv-nummer-swift/spec/index.md) |
| TypeScript | [`schweiz-ahv-nummer-typescript`](schweiz-ahv-nummer-typescript/) | [README](schweiz-ahv-nummer-typescript/README.md) | [spec](schweiz-ahv-nummer-typescript/spec/index.md) |
| Zig | [`schweiz-ahv-nummer-zig`](schweiz-ahv-nummer-zig/) | [README](schweiz-ahv-nummer-zig/README.md) | [spec](schweiz-ahv-nummer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
