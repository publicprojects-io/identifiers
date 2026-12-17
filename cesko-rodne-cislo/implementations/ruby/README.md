# cesko-rodne-cislo-with-ruby

Validate the **Birth Number / National Identification Number** of **Czech Republic** — Rodné číslo (RČ) (Česko) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`cesko-rodne-cislo`](https://github.com/publicprojects-io/cesko-rodne-cislo/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

**Where to find it:** Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-cesko-rodne-cislo
```

Or in a Gemfile:

```ruby
gem "publicprojects-cesko-rodne-cislo"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/cesko_rodne_cislo"`; everything lives in the module `PublicProjects::CeskoRodneCislo`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/cesko_rodne_cislo"

# A well-formed value passes.
PublicProjects::CeskoRodneCislo.validate("736028/5163") # => nil
PublicProjects::CeskoRodneCislo.valid?("736028/5163") # => true

# A malformed value fails with the rule it broke.
PublicProjects::CeskoRodneCislo.validate("§36028/5163") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/cesko_rodne_cislo"

typed = "736028/5163"
PublicProjects::CeskoRodneCislo.validate(typed) # => nil
PublicProjects::CeskoRodneCislo.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/cesko_rodne_cislo"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::CeskoRodneCislo.validate("§36028/5163")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/cesko_rodne_cislo"

number = PublicProjects::CeskoRodneCislo::Identifier.parse("736028/5163")
number.value # => "7360285163"
number.to_s # => "7360285163"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/cesko_rodne_cislo"

PublicProjects::CeskoRodneCislo.compact("736028/5163") # => "7360285163"
```

### 5. Check many values at once

```ruby
require "publicprojects/cesko_rodne_cislo"

inputs = ["736028/5163", "§36028/5163", ""]
inputs.select { |value| PublicProjects::CeskoRodneCislo.valid?(value) } # => ["736028/5163"]
inputs.count { |value| PublicProjects::CeskoRodneCislo.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/cesko_rodne_cislo"

error =
  begin
    PublicProjects::CeskoRodneCislo::Identifier.parse("§36028/5163")
  rescue PublicProjects::CeskoRodneCislo::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::CeskoRodneCislo.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::CeskoRodneCislo::Identifier.try_parse("§36028/5163") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `736028/5163` | `nil` |
| `710319/2745` | `nil` |
| `535319/123` | `nil` |
| `710319/2746` | `:checksum` |
| `711319/2745` | `:date` |
| `710319/123` | `:structure` |
| `71031927` | `:length` |
| `530101/123` | `nil` |
| `540101/123` | `:structure` |
| `047101/0012` | `nil` |
| `800101/0040` | `nil` |
| `010229/0016` | `:date` |
| `736028/5164` | `:checksum` |
| `§36028/5163` | `:characters` |

## Format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Validation rules

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§36028/5163` |
| `:length` | too few or too many characters once separators are removed | `71031927` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `710319/123` |
| `:date` | the embedded date of birth is not a real calendar date | `711319/2745` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `710319/2746` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::CeskoRodneCislo.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::CeskoRodneCislo.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::CeskoRodneCislo.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::CeskoRodneCislo.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::CeskoRodneCislo::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::CeskoRodneCislo::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::CeskoRodneCislo::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `cesko-rodne-cislo` for every input.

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

- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)
- [Specification](spec/index.md)
- Lily Design System `cesko-rodne-cislo-input` and `cesko-rodne-cislo-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
