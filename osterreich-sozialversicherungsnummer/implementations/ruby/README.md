# osterreich-sozialversicherungsnummer-with-ruby

Validate the **Social Insurance Number (SVNR)** of **Austria** — Sozialversicherungsnummer (SVNR) (Österreich) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`osterreich-sozialversicherungsnummer`](https://github.com/publicprojects-io/osterreich-sozialversicherungsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

| | |
|---|---|
| Country | Austria (Österreich), ISO 3166 code `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-osterreich-sozialversicherungsnummer
```

Or in a Gemfile:

```ruby
gem "publicprojects-osterreich-sozialversicherungsnummer"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/osterreich_sozialversicherungsnummer"`; everything lives in the module `PublicProjects::OsterreichSozialversicherungsnummer`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/osterreich_sozialversicherungsnummer"

# A well-formed value passes.
PublicProjects::OsterreichSozialversicherungsnummer.validate("1237 010180") # => nil
PublicProjects::OsterreichSozialversicherungsnummer.valid?("1237 010180") # => true

# A malformed value fails with the rule it broke.
PublicProjects::OsterreichSozialversicherungsnummer.validate("§237 010180") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/osterreich_sozialversicherungsnummer"

typed = "1237 010180"
PublicProjects::OsterreichSozialversicherungsnummer.validate(typed) # => nil
PublicProjects::OsterreichSozialversicherungsnummer.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/osterreich_sozialversicherungsnummer"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::OsterreichSozialversicherungsnummer.validate("§237 010180")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/osterreich_sozialversicherungsnummer"

number = PublicProjects::OsterreichSozialversicherungsnummer::Identifier.parse("1237 010180")
number.value # => "1237010180"
number.to_s # => "1237010180"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/osterreich_sozialversicherungsnummer"

PublicProjects::OsterreichSozialversicherungsnummer.compact("1237 010180") # => "1237010180"
```

### 5. Check many values at once

```ruby
require "publicprojects/osterreich_sozialversicherungsnummer"

inputs = ["1237 010180", "§237 010180", ""]
inputs.select { |value| PublicProjects::OsterreichSozialversicherungsnummer.valid?(value) } # => ["1237 010180"]
inputs.count { |value| PublicProjects::OsterreichSozialversicherungsnummer.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/osterreich_sozialversicherungsnummer"

error =
  begin
    PublicProjects::OsterreichSozialversicherungsnummer::Identifier.parse("§237 010180")
  rescue PublicProjects::OsterreichSozialversicherungsnummer::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::OsterreichSozialversicherungsnummer.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::OsterreichSozialversicherungsnummer::Identifier.try_parse("§237 010180") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1237 010180` | `nil` |
| `1238 010180` | `:checksum` |
| `1237 320180` | `:date` |
| `1237 01018` | `:length` |
| `0237010180` | `:structure` |
| `§237 010180` | `:characters` |

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Validation rules

Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§237 010180` |
| `:length` | too few or too many characters once separators are removed | `1237 01018` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0237010180` |
| `:date` | the embedded date of birth is not a real calendar date | `1237 320180` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1238 010180` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::OsterreichSozialversicherungsnummer.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::OsterreichSozialversicherungsnummer.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::OsterreichSozialversicherungsnummer.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::OsterreichSozialversicherungsnummer.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::OsterreichSozialversicherungsnummer::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::OsterreichSozialversicherungsnummer::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::OsterreichSozialversicherungsnummer::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `osterreich-sozialversicherungsnummer` for every input.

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

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- [Specification](spec/index.md)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
