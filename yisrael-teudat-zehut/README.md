# Israeli Identity Number (Israel)

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Example | `000000018` (compact form `000000018`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

## Format and validation rules

**Format:** Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

**Rules:** Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/yisrael-teudat-zehut-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/yisrael-teudat-zehut-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/yisrael-teudat-zehut-with-specifications/test-vectors.json)
- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`yisrael-teudat-zehut-c`](yisrael-teudat-zehut-c/) | [README](yisrael-teudat-zehut-c/README.md) | [spec](yisrael-teudat-zehut-c/spec/index.md) |
| C++ | [`yisrael-teudat-zehut-cpp`](yisrael-teudat-zehut-cpp/) | [README](yisrael-teudat-zehut-cpp/README.md) | [spec](yisrael-teudat-zehut-cpp/spec/index.md) |
| C# | [`yisrael-teudat-zehut-csharp`](yisrael-teudat-zehut-csharp/) | [README](yisrael-teudat-zehut-csharp/README.md) | [spec](yisrael-teudat-zehut-csharp/spec/index.md) |
| Elixir | [`yisrael-teudat-zehut-elixir`](yisrael-teudat-zehut-elixir/) | [README](yisrael-teudat-zehut-elixir/README.md) | [spec](yisrael-teudat-zehut-elixir/spec/index.md) |
| Go | [`yisrael-teudat-zehut-go`](yisrael-teudat-zehut-go/) | [README](yisrael-teudat-zehut-go/README.md) | [spec](yisrael-teudat-zehut-go/spec/index.md) |
| Java | [`yisrael-teudat-zehut-java`](yisrael-teudat-zehut-java/) | [README](yisrael-teudat-zehut-java/README.md) | [spec](yisrael-teudat-zehut-java/spec/index.md) |
| JavaScript | [`yisrael-teudat-zehut-javascript`](yisrael-teudat-zehut-javascript/) | [README](yisrael-teudat-zehut-javascript/README.md) | [spec](yisrael-teudat-zehut-javascript/spec/index.md) |
| Kotlin | [`yisrael-teudat-zehut-kotlin`](yisrael-teudat-zehut-kotlin/) | [README](yisrael-teudat-zehut-kotlin/README.md) | [spec](yisrael-teudat-zehut-kotlin/spec/index.md) |
| PHP | [`yisrael-teudat-zehut-php`](yisrael-teudat-zehut-php/) | [README](yisrael-teudat-zehut-php/README.md) | [spec](yisrael-teudat-zehut-php/spec/index.md) |
| Python | [`yisrael-teudat-zehut-python`](yisrael-teudat-zehut-python/) | [README](yisrael-teudat-zehut-python/README.md) | [spec](yisrael-teudat-zehut-python/spec/index.md) |
| Ruby | [`yisrael-teudat-zehut-ruby`](yisrael-teudat-zehut-ruby/) | [README](yisrael-teudat-zehut-ruby/README.md) | [spec](yisrael-teudat-zehut-ruby/spec/index.md) |
| Rust | [`yisrael-teudat-zehut-rust`](yisrael-teudat-zehut-rust/) | [README](yisrael-teudat-zehut-rust/README.md) | [spec](yisrael-teudat-zehut-rust/spec/index.md) |
| Swift | [`yisrael-teudat-zehut-swift`](yisrael-teudat-zehut-swift/) | [README](yisrael-teudat-zehut-swift/README.md) | [spec](yisrael-teudat-zehut-swift/spec/index.md) |
| TypeScript | [`yisrael-teudat-zehut-typescript`](yisrael-teudat-zehut-typescript/) | [README](yisrael-teudat-zehut-typescript/README.md) | [spec](yisrael-teudat-zehut-typescript/spec/index.md) |
| Zig | [`yisrael-teudat-zehut-zig`](yisrael-teudat-zehut-zig/) | [README](yisrael-teudat-zehut-zig/README.md) | [spec](yisrael-teudat-zehut-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
