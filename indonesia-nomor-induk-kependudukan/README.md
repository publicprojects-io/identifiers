# Population Identification Number (NIK) (Indonesia)

Validate the **Population Identification Number (NIK)** of **Indonesia** — Nomor Induk Kependudukan (NIK) (Indonesia) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Indonesia, ISO 3166 code `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Example | `3171 0145 0180 0001` (compact form `3171014501800001`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date` |

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

**Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

## Format and validation rules

**Format:** Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

**Rules:** Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/indonesia-nomor-induk-kependudukan-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/indonesia-nomor-induk-kependudukan-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/indonesia-nomor-induk-kependudukan-with-specifications/test-vectors.json)
- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`indonesia-nomor-induk-kependudukan-c`](indonesia-nomor-induk-kependudukan-c/) | [README](indonesia-nomor-induk-kependudukan-c/README.md) | [spec](indonesia-nomor-induk-kependudukan-c/spec/index.md) |
| C++ | [`indonesia-nomor-induk-kependudukan-cpp`](indonesia-nomor-induk-kependudukan-cpp/) | [README](indonesia-nomor-induk-kependudukan-cpp/README.md) | [spec](indonesia-nomor-induk-kependudukan-cpp/spec/index.md) |
| C# | [`indonesia-nomor-induk-kependudukan-csharp`](indonesia-nomor-induk-kependudukan-csharp/) | [README](indonesia-nomor-induk-kependudukan-csharp/README.md) | [spec](indonesia-nomor-induk-kependudukan-csharp/spec/index.md) |
| Elixir | [`indonesia-nomor-induk-kependudukan-elixir`](indonesia-nomor-induk-kependudukan-elixir/) | [README](indonesia-nomor-induk-kependudukan-elixir/README.md) | [spec](indonesia-nomor-induk-kependudukan-elixir/spec/index.md) |
| Go | [`indonesia-nomor-induk-kependudukan-go`](indonesia-nomor-induk-kependudukan-go/) | [README](indonesia-nomor-induk-kependudukan-go/README.md) | [spec](indonesia-nomor-induk-kependudukan-go/spec/index.md) |
| Java | [`indonesia-nomor-induk-kependudukan-java`](indonesia-nomor-induk-kependudukan-java/) | [README](indonesia-nomor-induk-kependudukan-java/README.md) | [spec](indonesia-nomor-induk-kependudukan-java/spec/index.md) |
| JavaScript | [`indonesia-nomor-induk-kependudukan-javascript`](indonesia-nomor-induk-kependudukan-javascript/) | [README](indonesia-nomor-induk-kependudukan-javascript/README.md) | [spec](indonesia-nomor-induk-kependudukan-javascript/spec/index.md) |
| Kotlin | [`indonesia-nomor-induk-kependudukan-kotlin`](indonesia-nomor-induk-kependudukan-kotlin/) | [README](indonesia-nomor-induk-kependudukan-kotlin/README.md) | [spec](indonesia-nomor-induk-kependudukan-kotlin/spec/index.md) |
| PHP | [`indonesia-nomor-induk-kependudukan-php`](indonesia-nomor-induk-kependudukan-php/) | [README](indonesia-nomor-induk-kependudukan-php/README.md) | [spec](indonesia-nomor-induk-kependudukan-php/spec/index.md) |
| Python | [`indonesia-nomor-induk-kependudukan-python`](indonesia-nomor-induk-kependudukan-python/) | [README](indonesia-nomor-induk-kependudukan-python/README.md) | [spec](indonesia-nomor-induk-kependudukan-python/spec/index.md) |
| Ruby | [`indonesia-nomor-induk-kependudukan-ruby`](indonesia-nomor-induk-kependudukan-ruby/) | [README](indonesia-nomor-induk-kependudukan-ruby/README.md) | [spec](indonesia-nomor-induk-kependudukan-ruby/spec/index.md) |
| Rust | [`indonesia-nomor-induk-kependudukan-rust`](indonesia-nomor-induk-kependudukan-rust/) | [README](indonesia-nomor-induk-kependudukan-rust/README.md) | [spec](indonesia-nomor-induk-kependudukan-rust/spec/index.md) |
| Swift | [`indonesia-nomor-induk-kependudukan-swift`](indonesia-nomor-induk-kependudukan-swift/) | [README](indonesia-nomor-induk-kependudukan-swift/README.md) | [spec](indonesia-nomor-induk-kependudukan-swift/spec/index.md) |
| TypeScript | [`indonesia-nomor-induk-kependudukan-typescript`](indonesia-nomor-induk-kependudukan-typescript/) | [README](indonesia-nomor-induk-kependudukan-typescript/README.md) | [spec](indonesia-nomor-induk-kependudukan-typescript/spec/index.md) |
| Zig | [`indonesia-nomor-induk-kependudukan-zig`](indonesia-nomor-induk-kependudukan-zig/) | [README](indonesia-nomor-induk-kependudukan-zig/README.md) | [spec](indonesia-nomor-induk-kependudukan-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
