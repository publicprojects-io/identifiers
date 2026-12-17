# Civil ID Number (Kuwait)

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Example | `290011501239` (compact form `290011501239`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

## Format and validation rules

**Format:** Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Rules:** Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/al-kuwayt-al-raqm-al-madani-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/al-kuwayt-al-raqm-al-madani-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/al-kuwayt-al-raqm-al-madani-with-specifications/test-vectors.json)
- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`al-kuwayt-al-raqm-al-madani-c`](al-kuwayt-al-raqm-al-madani-c/) | [README](al-kuwayt-al-raqm-al-madani-c/README.md) | [spec](al-kuwayt-al-raqm-al-madani-c/spec/index.md) |
| C++ | [`al-kuwayt-al-raqm-al-madani-cpp`](al-kuwayt-al-raqm-al-madani-cpp/) | [README](al-kuwayt-al-raqm-al-madani-cpp/README.md) | [spec](al-kuwayt-al-raqm-al-madani-cpp/spec/index.md) |
| C# | [`al-kuwayt-al-raqm-al-madani-csharp`](al-kuwayt-al-raqm-al-madani-csharp/) | [README](al-kuwayt-al-raqm-al-madani-csharp/README.md) | [spec](al-kuwayt-al-raqm-al-madani-csharp/spec/index.md) |
| Elixir | [`al-kuwayt-al-raqm-al-madani-elixir`](al-kuwayt-al-raqm-al-madani-elixir/) | [README](al-kuwayt-al-raqm-al-madani-elixir/README.md) | [spec](al-kuwayt-al-raqm-al-madani-elixir/spec/index.md) |
| Go | [`al-kuwayt-al-raqm-al-madani-go`](al-kuwayt-al-raqm-al-madani-go/) | [README](al-kuwayt-al-raqm-al-madani-go/README.md) | [spec](al-kuwayt-al-raqm-al-madani-go/spec/index.md) |
| Java | [`al-kuwayt-al-raqm-al-madani-java`](al-kuwayt-al-raqm-al-madani-java/) | [README](al-kuwayt-al-raqm-al-madani-java/README.md) | [spec](al-kuwayt-al-raqm-al-madani-java/spec/index.md) |
| JavaScript | [`al-kuwayt-al-raqm-al-madani-javascript`](al-kuwayt-al-raqm-al-madani-javascript/) | [README](al-kuwayt-al-raqm-al-madani-javascript/README.md) | [spec](al-kuwayt-al-raqm-al-madani-javascript/spec/index.md) |
| Kotlin | [`al-kuwayt-al-raqm-al-madani-kotlin`](al-kuwayt-al-raqm-al-madani-kotlin/) | [README](al-kuwayt-al-raqm-al-madani-kotlin/README.md) | [spec](al-kuwayt-al-raqm-al-madani-kotlin/spec/index.md) |
| PHP | [`al-kuwayt-al-raqm-al-madani-php`](al-kuwayt-al-raqm-al-madani-php/) | [README](al-kuwayt-al-raqm-al-madani-php/README.md) | [spec](al-kuwayt-al-raqm-al-madani-php/spec/index.md) |
| Python | [`al-kuwayt-al-raqm-al-madani-python`](al-kuwayt-al-raqm-al-madani-python/) | [README](al-kuwayt-al-raqm-al-madani-python/README.md) | [spec](al-kuwayt-al-raqm-al-madani-python/spec/index.md) |
| Ruby | [`al-kuwayt-al-raqm-al-madani-ruby`](al-kuwayt-al-raqm-al-madani-ruby/) | [README](al-kuwayt-al-raqm-al-madani-ruby/README.md) | [spec](al-kuwayt-al-raqm-al-madani-ruby/spec/index.md) |
| Rust | [`al-kuwayt-al-raqm-al-madani-rust`](al-kuwayt-al-raqm-al-madani-rust/) | [README](al-kuwayt-al-raqm-al-madani-rust/README.md) | [spec](al-kuwayt-al-raqm-al-madani-rust/spec/index.md) |
| Swift | [`al-kuwayt-al-raqm-al-madani-swift`](al-kuwayt-al-raqm-al-madani-swift/) | [README](al-kuwayt-al-raqm-al-madani-swift/README.md) | [spec](al-kuwayt-al-raqm-al-madani-swift/spec/index.md) |
| TypeScript | [`al-kuwayt-al-raqm-al-madani-typescript`](al-kuwayt-al-raqm-al-madani-typescript/) | [README](al-kuwayt-al-raqm-al-madani-typescript/README.md) | [spec](al-kuwayt-al-raqm-al-madani-typescript/spec/index.md) |
| Zig | [`al-kuwayt-al-raqm-al-madani-zig`](al-kuwayt-al-raqm-al-madani-zig/) | [README](al-kuwayt-al-raqm-al-madani-zig/README.md) | [spec](al-kuwayt-al-raqm-al-madani-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
