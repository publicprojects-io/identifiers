# South African Identity Number (South Africa)

Validate the **South African Identity Number** of **South Africa** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | South Africa, ISO 3166 code `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
| Example | `8001015009087` (compact form `8001015009087`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Structure`, `Checksum` |

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

**Where to find it:** Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

## Format and validation rules

**Format:** Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

**Rules:** Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit, and a Luhn check digit.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/south-africa-identity-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/south-africa-identity-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/south-africa-identity-number-with-specifications/test-vectors.json)
- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`south-africa-identity-number-c`](south-africa-identity-number-c/) | [README](south-africa-identity-number-c/README.md) | [spec](south-africa-identity-number-c/spec/index.md) |
| C++ | [`south-africa-identity-number-cpp`](south-africa-identity-number-cpp/) | [README](south-africa-identity-number-cpp/README.md) | [spec](south-africa-identity-number-cpp/spec/index.md) |
| C# | [`south-africa-identity-number-csharp`](south-africa-identity-number-csharp/) | [README](south-africa-identity-number-csharp/README.md) | [spec](south-africa-identity-number-csharp/spec/index.md) |
| Elixir | [`south-africa-identity-number-elixir`](south-africa-identity-number-elixir/) | [README](south-africa-identity-number-elixir/README.md) | [spec](south-africa-identity-number-elixir/spec/index.md) |
| Go | [`south-africa-identity-number-go`](south-africa-identity-number-go/) | [README](south-africa-identity-number-go/README.md) | [spec](south-africa-identity-number-go/spec/index.md) |
| Java | [`south-africa-identity-number-java`](south-africa-identity-number-java/) | [README](south-africa-identity-number-java/README.md) | [spec](south-africa-identity-number-java/spec/index.md) |
| JavaScript | [`south-africa-identity-number-javascript`](south-africa-identity-number-javascript/) | [README](south-africa-identity-number-javascript/README.md) | [spec](south-africa-identity-number-javascript/spec/index.md) |
| Kotlin | [`south-africa-identity-number-kotlin`](south-africa-identity-number-kotlin/) | [README](south-africa-identity-number-kotlin/README.md) | [spec](south-africa-identity-number-kotlin/spec/index.md) |
| PHP | [`south-africa-identity-number-php`](south-africa-identity-number-php/) | [README](south-africa-identity-number-php/README.md) | [spec](south-africa-identity-number-php/spec/index.md) |
| Python | [`south-africa-identity-number-python`](south-africa-identity-number-python/) | [README](south-africa-identity-number-python/README.md) | [spec](south-africa-identity-number-python/spec/index.md) |
| Ruby | [`south-africa-identity-number-ruby`](south-africa-identity-number-ruby/) | [README](south-africa-identity-number-ruby/README.md) | [spec](south-africa-identity-number-ruby/spec/index.md) |
| Rust | [`south-africa-identity-number-rust`](south-africa-identity-number-rust/) | [README](south-africa-identity-number-rust/README.md) | [spec](south-africa-identity-number-rust/spec/index.md) |
| Swift | [`south-africa-identity-number-swift`](south-africa-identity-number-swift/) | [README](south-africa-identity-number-swift/README.md) | [spec](south-africa-identity-number-swift/spec/index.md) |
| TypeScript | [`south-africa-identity-number-typescript`](south-africa-identity-number-typescript/) | [README](south-africa-identity-number-typescript/README.md) | [spec](south-africa-identity-number-typescript/spec/index.md) |
| Zig | [`south-africa-identity-number-zig`](south-africa-identity-number-zig/) | [README](south-africa-identity-number-zig/README.md) | [spec](south-africa-identity-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
