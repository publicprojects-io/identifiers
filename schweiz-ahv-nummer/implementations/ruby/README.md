# schweiz-ahv-nummer-with-ruby

Validate the **Swiss Social Security Number (AHV/AVS Number)** of **Switzerland** — AHV-Nummer / Numéro AVS (Schweiz / Suisse / Svizzera) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`schweiz-ahv-nummer`](https://github.com/publicprojects-io/schweiz-ahv-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

**Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-schweiz-ahv-nummer
```

Or in a Gemfile:

```ruby
gem "publicprojects-schweiz-ahv-nummer"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/schweiz_ahv_nummer"`; everything lives in the module `PublicProjects::SchweizAhvNummer`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/schweiz_ahv_nummer"

# A well-formed value passes.
PublicProjects::SchweizAhvNummer.validate("756.9217.0769.85") # => nil
PublicProjects::SchweizAhvNummer.valid?("756.9217.0769.85") # => true

# A malformed value fails with the rule it broke.
PublicProjects::SchweizAhvNummer.validate("§56.9217.0769.85") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/schweiz_ahv_nummer"

typed = "756.9217.0769.85"
PublicProjects::SchweizAhvNummer.validate(typed) # => nil
PublicProjects::SchweizAhvNummer.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/schweiz_ahv_nummer"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::SchweizAhvNummer.validate("§56.9217.0769.85")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/schweiz_ahv_nummer"

number = PublicProjects::SchweizAhvNummer::Identifier.parse("756.9217.0769.85")
number.value # => "7569217076985"
number.to_s # => "7569217076985"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/schweiz_ahv_nummer"

PublicProjects::SchweizAhvNummer.compact("756.9217.0769.85") # => "7569217076985"
```

### 5. Check many values at once

```ruby
require "publicprojects/schweiz_ahv_nummer"

inputs = ["756.9217.0769.85", "§56.9217.0769.85", ""]
inputs.select { |value| PublicProjects::SchweizAhvNummer.valid?(value) } # => ["756.9217.0769.85"]
inputs.count { |value| PublicProjects::SchweizAhvNummer.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/schweiz_ahv_nummer"

error =
  begin
    PublicProjects::SchweizAhvNummer::Identifier.parse("§56.9217.0769.85")
  rescue PublicProjects::SchweizAhvNummer::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::SchweizAhvNummer.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::SchweizAhvNummer::Identifier.try_parse("§56.9217.0769.85") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `756.9217.0769.85` | `nil` |
| `756.9217.0769.84` | `:checksum` |
| `757.9217.0769.85` | `:structure` |
| `756.9217.0769.8` | `:length` |
| `756.9217.0769.8x` | `:characters` |
| `756.9217.0706.00` | `nil` |
| `755.9217.0769.85` | `:structure` |
| `§56.9217.0769.85` | `:characters` |

## Format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Validation rules

Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `756.9217.0769.8x` |
| `:length` | too few or too many characters once separators are removed | `756.9217.0769.8` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `757.9217.0769.85` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `756.9217.0769.84` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::SchweizAhvNummer.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::SchweizAhvNummer.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::SchweizAhvNummer.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::SchweizAhvNummer.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::SchweizAhvNummer::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::SchweizAhvNummer::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::SchweizAhvNummer::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `schweiz-ahv-nummer` for every input.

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

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- [Specification](spec/index.md)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
