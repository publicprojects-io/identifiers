# National Identification Number (Thailand)

Validate the **National Identification Number** of **Thailand** — เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) (ประเทศไทย (Prathet Thai)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Thailand (ประเทศไทย (Prathet Thai)), ISO 3166 code `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Example | `1-1017-00203-51-4` (compact form `1101700203514`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

**Where to find it:** Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

## Format and validation rules

**Format:** Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

**Rules:** Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/prathet-thai-lek-prajam-tua-prachachon-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/prathet-thai-lek-prajam-tua-prachachon-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/prathet-thai-lek-prajam-tua-prachachon-with-specifications/test-vectors.json)
- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`prathet-thai-lek-prajam-tua-prachachon-c`](prathet-thai-lek-prajam-tua-prachachon-c/) | [README](prathet-thai-lek-prajam-tua-prachachon-c/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-c/spec/index.md) |
| C++ | [`prathet-thai-lek-prajam-tua-prachachon-cpp`](prathet-thai-lek-prajam-tua-prachachon-cpp/) | [README](prathet-thai-lek-prajam-tua-prachachon-cpp/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-cpp/spec/index.md) |
| C# | [`prathet-thai-lek-prajam-tua-prachachon-csharp`](prathet-thai-lek-prajam-tua-prachachon-csharp/) | [README](prathet-thai-lek-prajam-tua-prachachon-csharp/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-csharp/spec/index.md) |
| Elixir | [`prathet-thai-lek-prajam-tua-prachachon-elixir`](prathet-thai-lek-prajam-tua-prachachon-elixir/) | [README](prathet-thai-lek-prajam-tua-prachachon-elixir/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-elixir/spec/index.md) |
| Go | [`prathet-thai-lek-prajam-tua-prachachon-go`](prathet-thai-lek-prajam-tua-prachachon-go/) | [README](prathet-thai-lek-prajam-tua-prachachon-go/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-go/spec/index.md) |
| Java | [`prathet-thai-lek-prajam-tua-prachachon-java`](prathet-thai-lek-prajam-tua-prachachon-java/) | [README](prathet-thai-lek-prajam-tua-prachachon-java/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-java/spec/index.md) |
| JavaScript | [`prathet-thai-lek-prajam-tua-prachachon-javascript`](prathet-thai-lek-prajam-tua-prachachon-javascript/) | [README](prathet-thai-lek-prajam-tua-prachachon-javascript/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-javascript/spec/index.md) |
| Kotlin | [`prathet-thai-lek-prajam-tua-prachachon-kotlin`](prathet-thai-lek-prajam-tua-prachachon-kotlin/) | [README](prathet-thai-lek-prajam-tua-prachachon-kotlin/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-kotlin/spec/index.md) |
| PHP | [`prathet-thai-lek-prajam-tua-prachachon-php`](prathet-thai-lek-prajam-tua-prachachon-php/) | [README](prathet-thai-lek-prajam-tua-prachachon-php/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-php/spec/index.md) |
| Python | [`prathet-thai-lek-prajam-tua-prachachon-python`](prathet-thai-lek-prajam-tua-prachachon-python/) | [README](prathet-thai-lek-prajam-tua-prachachon-python/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-python/spec/index.md) |
| Ruby | [`prathet-thai-lek-prajam-tua-prachachon-ruby`](prathet-thai-lek-prajam-tua-prachachon-ruby/) | [README](prathet-thai-lek-prajam-tua-prachachon-ruby/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-ruby/spec/index.md) |
| Rust | [`prathet-thai-lek-prajam-tua-prachachon-rust`](prathet-thai-lek-prajam-tua-prachachon-rust/) | [README](prathet-thai-lek-prajam-tua-prachachon-rust/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-rust/spec/index.md) |
| Swift | [`prathet-thai-lek-prajam-tua-prachachon-swift`](prathet-thai-lek-prajam-tua-prachachon-swift/) | [README](prathet-thai-lek-prajam-tua-prachachon-swift/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-swift/spec/index.md) |
| TypeScript | [`prathet-thai-lek-prajam-tua-prachachon-typescript`](prathet-thai-lek-prajam-tua-prachachon-typescript/) | [README](prathet-thai-lek-prajam-tua-prachachon-typescript/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-typescript/spec/index.md) |
| Zig | [`prathet-thai-lek-prajam-tua-prachachon-zig`](prathet-thai-lek-prajam-tua-prachachon-zig/) | [README](prathet-thai-lek-prajam-tua-prachachon-zig/README.md) | [spec](prathet-thai-lek-prajam-tua-prachachon-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
