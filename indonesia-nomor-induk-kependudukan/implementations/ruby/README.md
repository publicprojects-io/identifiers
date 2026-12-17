# indonesia-nomor-induk-kependudukan-with-ruby

Validate the **Population Identification Number (NIK)** of **Indonesia** — Nomor Induk Kependudukan (NIK) (Indonesia) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`indonesia-nomor-induk-kependudukan`](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

**Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

| | |
|---|---|
| Country | Indonesia, ISO 3166 code `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-indonesia-nomor-induk-kependudukan
```

Or in a Gemfile:

```ruby
gem "publicprojects-indonesia-nomor-induk-kependudukan"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/indonesia_nomor_induk_kependudukan"`; everything lives in the module `PublicProjects::IndonesiaNomorIndukKependudukan`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/indonesia_nomor_induk_kependudukan"

# A well-formed value passes.
PublicProjects::IndonesiaNomorIndukKependudukan.validate("3171 0145 0180 0001") # => nil
PublicProjects::IndonesiaNomorIndukKependudukan.valid?("3171 0145 0180 0001") # => true

# A malformed value fails with the rule it broke.
PublicProjects::IndonesiaNomorIndukKependudukan.validate("§171 0145 0180 0001") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/indonesia_nomor_induk_kependudukan"

typed = "3171 0145 0180 0001"
PublicProjects::IndonesiaNomorIndukKependudukan.validate(typed) # => nil
PublicProjects::IndonesiaNomorIndukKependudukan.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/indonesia_nomor_induk_kependudukan"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::IndonesiaNomorIndukKependudukan.validate("§171 0145 0180 0001")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/indonesia_nomor_induk_kependudukan"

number = PublicProjects::IndonesiaNomorIndukKependudukan::Identifier.parse("3171 0145 0180 0001")
number.value # => "3171014501800001"
number.to_s # => "3171014501800001"
"stored #{number.value.length} characters" # => "stored 16 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/indonesia_nomor_induk_kependudukan"

PublicProjects::IndonesiaNomorIndukKependudukan.compact("3171 0145 0180 0001") # => "3171014501800001"
```

### 5. Check many values at once

```ruby
require "publicprojects/indonesia_nomor_induk_kependudukan"

inputs = ["3171 0145 0180 0001", "§171 0145 0180 0001", ""]
inputs.select { |value| PublicProjects::IndonesiaNomorIndukKependudukan.valid?(value) } # => ["3171 0145 0180 0001"]
inputs.count { |value| PublicProjects::IndonesiaNomorIndukKependudukan.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/indonesia_nomor_induk_kependudukan"

error =
  begin
    PublicProjects::IndonesiaNomorIndukKependudukan::Identifier.parse("§171 0145 0180 0001")
  rescue PublicProjects::IndonesiaNomorIndukKependudukan::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::IndonesiaNomorIndukKependudukan.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::IndonesiaNomorIndukKependudukan::Identifier.try_parse("§171 0145 0180 0001") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3171 0145 0180 0001` | `nil` |
| `3171010110800001` | `nil` |
| `3171015110800001` | `nil` |
| `3171013110800001` | `nil` |
| `3171011113800001` | `:date` |
| `317101011080000` | `:length` |
| `0071014501800001` | `:structure` |
| `§171 0145 0180 0001` | `:characters` |

## Format

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

## Validation rules

Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§171 0145 0180 0001` |
| `:length` | too few or too many characters once separators are removed | `317101011080000` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0071014501800001` |
| `:date` | the embedded date of birth is not a real calendar date | `3171011113800001` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::IndonesiaNomorIndukKependudukan.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::IndonesiaNomorIndukKependudukan.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::IndonesiaNomorIndukKependudukan.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::IndonesiaNomorIndukKependudukan.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::IndonesiaNomorIndukKependudukan::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::IndonesiaNomorIndukKependudukan::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::IndonesiaNomorIndukKependudukan::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `indonesia-nomor-induk-kependudukan` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)
- [Specification](spec/index.md)
- Lily Design System `indonesia-nomor-induk-kependudukan-input` and `indonesia-nomor-induk-kependudukan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
