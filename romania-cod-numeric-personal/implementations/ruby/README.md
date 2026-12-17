# romania-cod-numeric-personal-with-ruby

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-romania-cod-numeric-personal
```

Or in a Gemfile:

```ruby
gem "publicprojects-romania-cod-numeric-personal"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/romania_cod_numeric_personal"`; everything lives in the module `PublicProjects::RomaniaCodNumericPersonal`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/romania_cod_numeric_personal"

# A well-formed value passes.
PublicProjects::RomaniaCodNumericPersonal.validate("1800101221144") # => nil
PublicProjects::RomaniaCodNumericPersonal.valid?("1800101221144") # => true

# A malformed value fails with the rule it broke.
PublicProjects::RomaniaCodNumericPersonal.validate("§800101221144") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/romania_cod_numeric_personal"

typed = "1800101221144"
PublicProjects::RomaniaCodNumericPersonal.validate(typed) # => nil
PublicProjects::RomaniaCodNumericPersonal.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/romania_cod_numeric_personal"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::RomaniaCodNumericPersonal.validate("§800101221144")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/romania_cod_numeric_personal"

number = PublicProjects::RomaniaCodNumericPersonal::Identifier.parse("1800101221144")
number.value # => "1800101221144"
number.to_s # => "1800101221144"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/romania_cod_numeric_personal"

PublicProjects::RomaniaCodNumericPersonal.compact("1800101221144") # => "1800101221144"
```

### 5. Check many values at once

```ruby
require "publicprojects/romania_cod_numeric_personal"

inputs = ["1800101221144", "§800101221144", ""]
inputs.select { |value| PublicProjects::RomaniaCodNumericPersonal.valid?(value) } # => ["1800101221144"]
inputs.count { |value| PublicProjects::RomaniaCodNumericPersonal.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/romania_cod_numeric_personal"

error =
  begin
    PublicProjects::RomaniaCodNumericPersonal::Identifier.parse("§800101221144")
  rescue PublicProjects::RomaniaCodNumericPersonal::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::RomaniaCodNumericPersonal.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::RomaniaCodNumericPersonal::Identifier.try_parse("§800101221144") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1800101221144` | `nil` |
| `1800101221145` | `:checksum` |
| `1800101991144` | `:structure` |
| `1800231221144` | `:date` |
| `180010122114` | `:length` |
| `180010122114x` | `:characters` |
| `5000229510010` | `nil` |
| `7990229010012` | `nil` |
| `1800101010041` | `nil` |
| `0800101221144` | `:structure` |
| `1800101471144` | `:structure` |
| `3000229010010` | `:date` |
| `§800101221144` | `:characters` |

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Validation rules

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `180010122114x` |
| `:length` | too few or too many characters once separators are removed | `180010122114` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1800101991144` |
| `:date` | the embedded date of birth is not a real calendar date | `1800231221144` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1800101221145` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::RomaniaCodNumericPersonal.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::RomaniaCodNumericPersonal.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::RomaniaCodNumericPersonal.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::RomaniaCodNumericPersonal.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::RomaniaCodNumericPersonal::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::RomaniaCodNumericPersonal::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::RomaniaCodNumericPersonal::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `romania-cod-numeric-personal` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- [Specification](spec/index.md)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
