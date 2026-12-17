# pakistan-computerized-national-identity-card-with-ruby

Validate the **Computerized National Identity Card Number (CNIC)** of **Pakistan** — قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) (پاکستان (Pākistān)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`pakistan-computerized-national-identity-card`](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-pakistan-computerized-national-identity-card
```

Or in a Gemfile:

```ruby
gem "publicprojects-pakistan-computerized-national-identity-card"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/pakistan_computerized_national_identity_card"`; everything lives in the module `PublicProjects::PakistanComputerizedNationalIdentityCard`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/pakistan_computerized_national_identity_card"

# A well-formed value passes.
PublicProjects::PakistanComputerizedNationalIdentityCard.validate("35202-1234567-1") # => nil
PublicProjects::PakistanComputerizedNationalIdentityCard.valid?("35202-1234567-1") # => true

# A malformed value fails with the rule it broke.
PublicProjects::PakistanComputerizedNationalIdentityCard.validate("§5202-1234567-1") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/pakistan_computerized_national_identity_card"

typed = "35202-1234567-1"
PublicProjects::PakistanComputerizedNationalIdentityCard.validate(typed) # => nil
PublicProjects::PakistanComputerizedNationalIdentityCard.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/pakistan_computerized_national_identity_card"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::PakistanComputerizedNationalIdentityCard.validate("§5202-1234567-1")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/pakistan_computerized_national_identity_card"

number = PublicProjects::PakistanComputerizedNationalIdentityCard::Identifier.parse("35202-1234567-1")
number.value # => "3520212345671"
number.to_s # => "3520212345671"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/pakistan_computerized_national_identity_card"

PublicProjects::PakistanComputerizedNationalIdentityCard.compact("35202-1234567-1") # => "3520212345671"
```

### 5. Check many values at once

```ruby
require "publicprojects/pakistan_computerized_national_identity_card"

inputs = ["35202-1234567-1", "§5202-1234567-1", ""]
inputs.select { |value| PublicProjects::PakistanComputerizedNationalIdentityCard.valid?(value) } # => ["35202-1234567-1"]
inputs.count { |value| PublicProjects::PakistanComputerizedNationalIdentityCard.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/pakistan_computerized_national_identity_card"

error =
  begin
    PublicProjects::PakistanComputerizedNationalIdentityCard::Identifier.parse("§5202-1234567-1")
  rescue PublicProjects::PakistanComputerizedNationalIdentityCard::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::PakistanComputerizedNationalIdentityCard.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::PakistanComputerizedNationalIdentityCard::Identifier.try_parse("§5202-1234567-1") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `35202-1234567-1` | `nil` |
| `352021234567` | `:length` |
| `0520212345671` | `:structure` |
| `§5202-1234567-1` | `:characters` |

## Format

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

## Validation rules

Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§5202-1234567-1` |
| `:length` | too few or too many characters once separators are removed | `352021234567` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0520212345671` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::PakistanComputerizedNationalIdentityCard.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::PakistanComputerizedNationalIdentityCard.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::PakistanComputerizedNationalIdentityCard.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::PakistanComputerizedNationalIdentityCard.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::PakistanComputerizedNationalIdentityCard::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::PakistanComputerizedNationalIdentityCard::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::PakistanComputerizedNationalIdentityCard::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `pakistan-computerized-national-identity-card` for every input.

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

- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `pakistan-computerized-national-identity-card-input` and `pakistan-computerized-national-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
