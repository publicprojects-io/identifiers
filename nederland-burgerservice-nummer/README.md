# Citizen Service Number (BSN) (Netherlands)

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Example | `111222333` (compact form `111222333`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

## Format and validation rules

**Format:** 9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

**Rules:** Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/nederland-burgerservice-nummer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/nederland-burgerservice-nummer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/nederland-burgerservice-nummer-with-specifications/test-vectors.json)
- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`nederland-burgerservice-nummer-c`](nederland-burgerservice-nummer-c/) | [README](nederland-burgerservice-nummer-c/README.md) | [spec](nederland-burgerservice-nummer-c/spec/index.md) |
| C++ | [`nederland-burgerservice-nummer-cpp`](nederland-burgerservice-nummer-cpp/) | [README](nederland-burgerservice-nummer-cpp/README.md) | [spec](nederland-burgerservice-nummer-cpp/spec/index.md) |
| C# | [`nederland-burgerservice-nummer-csharp`](nederland-burgerservice-nummer-csharp/) | [README](nederland-burgerservice-nummer-csharp/README.md) | [spec](nederland-burgerservice-nummer-csharp/spec/index.md) |
| Elixir | [`nederland-burgerservice-nummer-elixir`](nederland-burgerservice-nummer-elixir/) | [README](nederland-burgerservice-nummer-elixir/README.md) | [spec](nederland-burgerservice-nummer-elixir/spec/index.md) |
| Go | [`nederland-burgerservice-nummer-go`](nederland-burgerservice-nummer-go/) | [README](nederland-burgerservice-nummer-go/README.md) | [spec](nederland-burgerservice-nummer-go/spec/index.md) |
| Java | [`nederland-burgerservice-nummer-java`](nederland-burgerservice-nummer-java/) | [README](nederland-burgerservice-nummer-java/README.md) | [spec](nederland-burgerservice-nummer-java/spec/index.md) |
| JavaScript | [`nederland-burgerservice-nummer-javascript`](nederland-burgerservice-nummer-javascript/) | [README](nederland-burgerservice-nummer-javascript/README.md) | [spec](nederland-burgerservice-nummer-javascript/spec/index.md) |
| Kotlin | [`nederland-burgerservice-nummer-kotlin`](nederland-burgerservice-nummer-kotlin/) | [README](nederland-burgerservice-nummer-kotlin/README.md) | [spec](nederland-burgerservice-nummer-kotlin/spec/index.md) |
| PHP | [`nederland-burgerservice-nummer-php`](nederland-burgerservice-nummer-php/) | [README](nederland-burgerservice-nummer-php/README.md) | [spec](nederland-burgerservice-nummer-php/spec/index.md) |
| Python | [`nederland-burgerservice-nummer-python`](nederland-burgerservice-nummer-python/) | [README](nederland-burgerservice-nummer-python/README.md) | [spec](nederland-burgerservice-nummer-python/spec/index.md) |
| Ruby | [`nederland-burgerservice-nummer-ruby`](nederland-burgerservice-nummer-ruby/) | [README](nederland-burgerservice-nummer-ruby/README.md) | [spec](nederland-burgerservice-nummer-ruby/spec/index.md) |
| Rust | [`nederland-burgerservice-nummer-rust`](nederland-burgerservice-nummer-rust/) | [README](nederland-burgerservice-nummer-rust/README.md) | [spec](nederland-burgerservice-nummer-rust/spec/index.md) |
| Swift | [`nederland-burgerservice-nummer-swift`](nederland-burgerservice-nummer-swift/) | [README](nederland-burgerservice-nummer-swift/README.md) | [spec](nederland-burgerservice-nummer-swift/spec/index.md) |
| TypeScript | [`nederland-burgerservice-nummer-typescript`](nederland-burgerservice-nummer-typescript/) | [README](nederland-burgerservice-nummer-typescript/README.md) | [spec](nederland-burgerservice-nummer-typescript/spec/index.md) |
| Zig | [`nederland-burgerservice-nummer-zig`](nederland-burgerservice-nummer-zig/) | [README](nederland-burgerservice-nummer-zig/README.md) | [spec](nederland-burgerservice-nummer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
