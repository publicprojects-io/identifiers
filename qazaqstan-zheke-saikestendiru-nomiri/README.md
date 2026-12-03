# Individual Identification Number (IIN) (Kazakhstan)

Validate the **Individual Identification Number (IIN)** of **Kazakhstan** — Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) (Қазақстан (Qazaqstan)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)), ISO 3166 code `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Example | `950101300016` (compact form `950101300016`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

**Where to find it:** Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

## Format and validation rules

**Format:** Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

**Rules:** Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/qazaqstan-zheke-saikestendiru-nomiri-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/qazaqstan-zheke-saikestendiru-nomiri-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/qazaqstan-zheke-saikestendiru-nomiri-with-specifications/test-vectors.json)
- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`qazaqstan-zheke-saikestendiru-nomiri-c`](qazaqstan-zheke-saikestendiru-nomiri-c/) | [README](qazaqstan-zheke-saikestendiru-nomiri-c/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-c/spec/index.md) |
| C++ | [`qazaqstan-zheke-saikestendiru-nomiri-cpp`](qazaqstan-zheke-saikestendiru-nomiri-cpp/) | [README](qazaqstan-zheke-saikestendiru-nomiri-cpp/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-cpp/spec/index.md) |
| C# | [`qazaqstan-zheke-saikestendiru-nomiri-csharp`](qazaqstan-zheke-saikestendiru-nomiri-csharp/) | [README](qazaqstan-zheke-saikestendiru-nomiri-csharp/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-csharp/spec/index.md) |
| Elixir | [`qazaqstan-zheke-saikestendiru-nomiri-elixir`](qazaqstan-zheke-saikestendiru-nomiri-elixir/) | [README](qazaqstan-zheke-saikestendiru-nomiri-elixir/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-elixir/spec/index.md) |
| Go | [`qazaqstan-zheke-saikestendiru-nomiri-go`](qazaqstan-zheke-saikestendiru-nomiri-go/) | [README](qazaqstan-zheke-saikestendiru-nomiri-go/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-go/spec/index.md) |
| Java | [`qazaqstan-zheke-saikestendiru-nomiri-java`](qazaqstan-zheke-saikestendiru-nomiri-java/) | [README](qazaqstan-zheke-saikestendiru-nomiri-java/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-java/spec/index.md) |
| JavaScript | [`qazaqstan-zheke-saikestendiru-nomiri-javascript`](qazaqstan-zheke-saikestendiru-nomiri-javascript/) | [README](qazaqstan-zheke-saikestendiru-nomiri-javascript/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-javascript/spec/index.md) |
| Kotlin | [`qazaqstan-zheke-saikestendiru-nomiri-kotlin`](qazaqstan-zheke-saikestendiru-nomiri-kotlin/) | [README](qazaqstan-zheke-saikestendiru-nomiri-kotlin/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-kotlin/spec/index.md) |
| PHP | [`qazaqstan-zheke-saikestendiru-nomiri-php`](qazaqstan-zheke-saikestendiru-nomiri-php/) | [README](qazaqstan-zheke-saikestendiru-nomiri-php/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-php/spec/index.md) |
| Python | [`qazaqstan-zheke-saikestendiru-nomiri-python`](qazaqstan-zheke-saikestendiru-nomiri-python/) | [README](qazaqstan-zheke-saikestendiru-nomiri-python/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-python/spec/index.md) |
| Ruby | [`qazaqstan-zheke-saikestendiru-nomiri-ruby`](qazaqstan-zheke-saikestendiru-nomiri-ruby/) | [README](qazaqstan-zheke-saikestendiru-nomiri-ruby/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-ruby/spec/index.md) |
| Rust | [`qazaqstan-zheke-saikestendiru-nomiri-rust`](qazaqstan-zheke-saikestendiru-nomiri-rust/) | [README](qazaqstan-zheke-saikestendiru-nomiri-rust/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-rust/spec/index.md) |
| Swift | [`qazaqstan-zheke-saikestendiru-nomiri-swift`](qazaqstan-zheke-saikestendiru-nomiri-swift/) | [README](qazaqstan-zheke-saikestendiru-nomiri-swift/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-swift/spec/index.md) |
| TypeScript | [`qazaqstan-zheke-saikestendiru-nomiri-typescript`](qazaqstan-zheke-saikestendiru-nomiri-typescript/) | [README](qazaqstan-zheke-saikestendiru-nomiri-typescript/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-typescript/spec/index.md) |
| Zig | [`qazaqstan-zheke-saikestendiru-nomiri-zig`](qazaqstan-zheke-saikestendiru-nomiri-zig/) | [README](qazaqstan-zheke-saikestendiru-nomiri-zig/README.md) | [spec](qazaqstan-zheke-saikestendiru-nomiri-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
