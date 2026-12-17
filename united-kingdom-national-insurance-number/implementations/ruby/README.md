# united-kingdom-national-insurance-number-with-ruby

Validate the **National Insurance Number (NINO)** of **United Kingdom** in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-united-kingdom-national-insurance-number
```

Or in a Gemfile:

```ruby
gem "publicprojects-united-kingdom-national-insurance-number"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/united_kingdom_national_insurance_number"`; everything lives in the module `PublicProjects::UnitedKingdomNationalInsuranceNumber`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/united_kingdom_national_insurance_number"

# A well-formed value passes.
PublicProjects::UnitedKingdomNationalInsuranceNumber.validate("AB 12 34 56 C") # => nil
PublicProjects::UnitedKingdomNationalInsuranceNumber.valid?("AB 12 34 56 C") # => true

# A malformed value fails with the rule it broke.
PublicProjects::UnitedKingdomNationalInsuranceNumber.validate("§B 12 34 56 C") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/united_kingdom_national_insurance_number"

typed = "AB 12 34 56 C"
PublicProjects::UnitedKingdomNationalInsuranceNumber.validate(typed) # => nil
PublicProjects::UnitedKingdomNationalInsuranceNumber.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/united_kingdom_national_insurance_number"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::UnitedKingdomNationalInsuranceNumber.validate("§B 12 34 56 C")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/united_kingdom_national_insurance_number"

number = PublicProjects::UnitedKingdomNationalInsuranceNumber::Identifier.parse("AB 12 34 56 C")
number.value # => "AB123456C"
number.to_s # => "AB123456C"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/united_kingdom_national_insurance_number"

PublicProjects::UnitedKingdomNationalInsuranceNumber.compact("AB 12 34 56 C") # => "AB123456C"
```

### 5. Check many values at once

```ruby
require "publicprojects/united_kingdom_national_insurance_number"

inputs = ["AB 12 34 56 C", "§B 12 34 56 C", ""]
inputs.select { |value| PublicProjects::UnitedKingdomNationalInsuranceNumber.valid?(value) } # => ["AB 12 34 56 C"]
inputs.count { |value| PublicProjects::UnitedKingdomNationalInsuranceNumber.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/united_kingdom_national_insurance_number"

error =
  begin
    PublicProjects::UnitedKingdomNationalInsuranceNumber::Identifier.parse("§B 12 34 56 C")
  rescue PublicProjects::UnitedKingdomNationalInsuranceNumber::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::UnitedKingdomNationalInsuranceNumber.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::UnitedKingdomNationalInsuranceNumber::Identifier.try_parse("§B 12 34 56 C") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `nil` |
| `JG103759A` | `nil` |
| `DA123456C` | `:structure` |
| `AO123456C` | `:structure` |
| `BG123456C` | `:structure` |
| `ZZ123456C` | `:structure` |
| `AB123456E` | `:structure` |
| `AB12345C` | `:length` |
| `AB123456A` | `nil` |
| `§B 12 34 56 C` | `:characters` |

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `:length` | too few or too many characters once separators are removed | `AB12345C` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::UnitedKingdomNationalInsuranceNumber.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::UnitedKingdomNationalInsuranceNumber.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::UnitedKingdomNationalInsuranceNumber.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::UnitedKingdomNationalInsuranceNumber.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::UnitedKingdomNationalInsuranceNumber::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::UnitedKingdomNationalInsuranceNumber::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::UnitedKingdomNationalInsuranceNumber::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-insurance-number` for every input.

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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
