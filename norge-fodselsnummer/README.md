# Birth Number / 11-digit Personal ID (Norway)

Validate the **Birth Number / 11-digit Personal ID** of **Norway** — Fødselsnummer (Norge) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Norway (Norge), ISO 3166 code `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Example | `01010750160` (compact form `01010750160`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

**Where to find it:** Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

## Format and validation rules

**Format:** 11 digits where the first 6 represent the date of birth (DDMMYY).

**Rules:** Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/norge-fodselsnummer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/norge-fodselsnummer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/norge-fodselsnummer-with-specifications/test-vectors.json)
- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`norge-fodselsnummer-c`](norge-fodselsnummer-c/) | [README](norge-fodselsnummer-c/README.md) | [spec](norge-fodselsnummer-c/spec/index.md) |
| C++ | [`norge-fodselsnummer-cpp`](norge-fodselsnummer-cpp/) | [README](norge-fodselsnummer-cpp/README.md) | [spec](norge-fodselsnummer-cpp/spec/index.md) |
| C# | [`norge-fodselsnummer-csharp`](norge-fodselsnummer-csharp/) | [README](norge-fodselsnummer-csharp/README.md) | [spec](norge-fodselsnummer-csharp/spec/index.md) |
| Elixir | [`norge-fodselsnummer-elixir`](norge-fodselsnummer-elixir/) | [README](norge-fodselsnummer-elixir/README.md) | [spec](norge-fodselsnummer-elixir/spec/index.md) |
| Go | [`norge-fodselsnummer-go`](norge-fodselsnummer-go/) | [README](norge-fodselsnummer-go/README.md) | [spec](norge-fodselsnummer-go/spec/index.md) |
| Java | [`norge-fodselsnummer-java`](norge-fodselsnummer-java/) | [README](norge-fodselsnummer-java/README.md) | [spec](norge-fodselsnummer-java/spec/index.md) |
| JavaScript | [`norge-fodselsnummer-javascript`](norge-fodselsnummer-javascript/) | [README](norge-fodselsnummer-javascript/README.md) | [spec](norge-fodselsnummer-javascript/spec/index.md) |
| Kotlin | [`norge-fodselsnummer-kotlin`](norge-fodselsnummer-kotlin/) | [README](norge-fodselsnummer-kotlin/README.md) | [spec](norge-fodselsnummer-kotlin/spec/index.md) |
| PHP | [`norge-fodselsnummer-php`](norge-fodselsnummer-php/) | [README](norge-fodselsnummer-php/README.md) | [spec](norge-fodselsnummer-php/spec/index.md) |
| Python | [`norge-fodselsnummer-python`](norge-fodselsnummer-python/) | [README](norge-fodselsnummer-python/README.md) | [spec](norge-fodselsnummer-python/spec/index.md) |
| Ruby | [`norge-fodselsnummer-ruby`](norge-fodselsnummer-ruby/) | [README](norge-fodselsnummer-ruby/README.md) | [spec](norge-fodselsnummer-ruby/spec/index.md) |
| Rust | [`norge-fodselsnummer-rust`](norge-fodselsnummer-rust/) | [README](norge-fodselsnummer-rust/README.md) | [spec](norge-fodselsnummer-rust/spec/index.md) |
| Swift | [`norge-fodselsnummer-swift`](norge-fodselsnummer-swift/) | [README](norge-fodselsnummer-swift/README.md) | [spec](norge-fodselsnummer-swift/spec/index.md) |
| TypeScript | [`norge-fodselsnummer-typescript`](norge-fodselsnummer-typescript/) | [README](norge-fodselsnummer-typescript/README.md) | [spec](norge-fodselsnummer-typescript/spec/index.md) |
| Zig | [`norge-fodselsnummer-zig`](norge-fodselsnummer-zig/) | [README](norge-fodselsnummer-zig/README.md) | [spec](norge-fodselsnummer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
