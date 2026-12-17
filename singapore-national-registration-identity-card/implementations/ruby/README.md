# singapore-national-registration-identity-card-with-ruby

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`singapore-national-registration-identity-card`](https://github.com/publicprojects-io/singapore-national-registration-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-singapore-national-registration-identity-card
```

Or in a Gemfile:

```ruby
gem "publicprojects-singapore-national-registration-identity-card"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/singapore_national_registration_identity_card"`; everything lives in the module `PublicProjects::SingaporeNationalRegistrationIdentityCard`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/singapore_national_registration_identity_card"

# A well-formed value passes.
PublicProjects::SingaporeNationalRegistrationIdentityCard.validate("S1234567D") # => nil
PublicProjects::SingaporeNationalRegistrationIdentityCard.valid?("S1234567D") # => true

# A malformed value fails with the rule it broke.
PublicProjects::SingaporeNationalRegistrationIdentityCard.validate("§1234567D") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/singapore_national_registration_identity_card"

typed = "S1234567D"
PublicProjects::SingaporeNationalRegistrationIdentityCard.validate(typed) # => nil
PublicProjects::SingaporeNationalRegistrationIdentityCard.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/singapore_national_registration_identity_card"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::SingaporeNationalRegistrationIdentityCard.validate("§1234567D")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/singapore_national_registration_identity_card"

number = PublicProjects::SingaporeNationalRegistrationIdentityCard::Identifier.parse("S1234567D")
number.value # => "S1234567D"
number.to_s # => "S1234567D"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/singapore_national_registration_identity_card"

PublicProjects::SingaporeNationalRegistrationIdentityCard.compact("S1234567D") # => "S1234567D"
```

### 5. Check many values at once

```ruby
require "publicprojects/singapore_national_registration_identity_card"

inputs = ["S1234567D", "§1234567D", ""]
inputs.select { |value| PublicProjects::SingaporeNationalRegistrationIdentityCard.valid?(value) } # => ["S1234567D"]
inputs.count { |value| PublicProjects::SingaporeNationalRegistrationIdentityCard.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/singapore_national_registration_identity_card"

error =
  begin
    PublicProjects::SingaporeNationalRegistrationIdentityCard::Identifier.parse("§1234567D")
  rescue PublicProjects::SingaporeNationalRegistrationIdentityCard::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::SingaporeNationalRegistrationIdentityCard.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::SingaporeNationalRegistrationIdentityCard::Identifier.try_parse("§1234567D") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `S1234567D` | `nil` |
| `T1234567J` | `nil` |
| `F1234567N` | `nil` |
| `G1234567X` | `nil` |
| `S1234567` | `:length` |
| `01234567D` | `:structure` |
| `F1234567D` | `:checksum` |
| `§1234567D` | `:characters` |

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Validation rules

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567D` |
| `:length` | too few or too many characters once separators are removed | `S1234567` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567D` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `F1234567D` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::SingaporeNationalRegistrationIdentityCard.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::SingaporeNationalRegistrationIdentityCard.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::SingaporeNationalRegistrationIdentityCard.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::SingaporeNationalRegistrationIdentityCard.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::SingaporeNationalRegistrationIdentityCard::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::SingaporeNationalRegistrationIdentityCard::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::SingaporeNationalRegistrationIdentityCard::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `singapore-national-registration-identity-card` for every input.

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

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
