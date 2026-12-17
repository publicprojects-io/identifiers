# south-africa-identity-number-with-ruby

Validate the **South African Identity Number** of **South Africa** in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`south-africa-identity-number`](https://github.com/publicprojects-io/south-africa-identity-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

**Where to find it:** Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

| | |
|---|---|
| Country | South Africa, ISO 3166 code `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-south-africa-identity-number
```

Or in a Gemfile:

```ruby
gem "publicprojects-south-africa-identity-number"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/south_africa_identity_number"`; everything lives in the module `PublicProjects::SouthAfricaIdentityNumber`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/south_africa_identity_number"

# A well-formed value passes.
PublicProjects::SouthAfricaIdentityNumber.validate("8001015009087") # => nil
PublicProjects::SouthAfricaIdentityNumber.valid?("8001015009087") # => true

# A malformed value fails with the rule it broke.
PublicProjects::SouthAfricaIdentityNumber.validate("§001015009087") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/south_africa_identity_number"

typed = "8001015009087"
PublicProjects::SouthAfricaIdentityNumber.validate(typed) # => nil
PublicProjects::SouthAfricaIdentityNumber.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/south_africa_identity_number"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::SouthAfricaIdentityNumber.validate("§001015009087")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/south_africa_identity_number"

number = PublicProjects::SouthAfricaIdentityNumber::Identifier.parse("8001015009087")
number.value # => "8001015009087"
number.to_s # => "8001015009087"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/south_africa_identity_number"

PublicProjects::SouthAfricaIdentityNumber.compact("8001015009087") # => "8001015009087"
```

### 5. Check many values at once

```ruby
require "publicprojects/south_africa_identity_number"

inputs = ["8001015009087", "§001015009087", ""]
inputs.select { |value| PublicProjects::SouthAfricaIdentityNumber.valid?(value) } # => ["8001015009087"]
inputs.count { |value| PublicProjects::SouthAfricaIdentityNumber.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/south_africa_identity_number"

error =
  begin
    PublicProjects::SouthAfricaIdentityNumber::Identifier.parse("§001015009087")
  rescue PublicProjects::SouthAfricaIdentityNumber::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::SouthAfricaIdentityNumber.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::SouthAfricaIdentityNumber::Identifier.try_parse("§001015009087") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8001015009087` | `nil` |
| `8001015009086` | `:checksum` |
| `8013015009087` | `:date` |
| `800101500908` | `:length` |
| `800101500908x` | `:characters` |
| `8001015009287` | `:structure` |
| `§001015009087` | `:characters` |

## Format

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit, and a Luhn check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101500908x` |
| `:length` | too few or too many characters once separators are removed | `800101500908` |
| `:date` | the embedded date of birth is not a real calendar date | `8013015009087` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `8001015009287` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8001015009086` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::SouthAfricaIdentityNumber.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::SouthAfricaIdentityNumber.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::SouthAfricaIdentityNumber.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::SouthAfricaIdentityNumber.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::SouthAfricaIdentityNumber::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::SouthAfricaIdentityNumber::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::SouthAfricaIdentityNumber::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `south-africa-identity-number` for every input.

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

- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)
- [Specification](spec/index.md)
- Lily Design System `south-africa-identity-number-input` and `south-africa-identity-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
