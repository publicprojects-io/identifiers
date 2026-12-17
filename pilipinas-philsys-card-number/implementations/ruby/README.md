# pilipinas-philsys-card-number-with-ruby

Validate the **PhilSys Card Number (PCN)** of **Philippines** — PhilSys Card Number (PCN) (Pilipinas) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`pilipinas-philsys-card-number`](https://github.com/publicprojects-io/pilipinas-philsys-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

**Where to find it:** Printed on the front of the PhilID card and the ePhilID, and encoded in its signed QR code.

| | |
|---|---|
| Country | Philippines (Pilipinas), ISO 3166 code `PH` |
| Identifier | PhilSys Card Number (PCN) |
| Native name | PhilSys Card Number (PCN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-pilipinas-philsys-card-number
```

Or in a Gemfile:

```ruby
gem "publicprojects-pilipinas-philsys-card-number"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/pilipinas_philsys_card_number"`; everything lives in the module `PublicProjects::PilipinasPhilsysCardNumber`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/pilipinas_philsys_card_number"

# A well-formed value passes.
PublicProjects::PilipinasPhilsysCardNumber.validate("1234-5678-9012-3456") # => nil
PublicProjects::PilipinasPhilsysCardNumber.valid?("1234-5678-9012-3456") # => true

# A malformed value fails with the rule it broke.
PublicProjects::PilipinasPhilsysCardNumber.validate("§234-5678-9012-3456") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/pilipinas_philsys_card_number"

typed = "1234-5678-9012-3456"
PublicProjects::PilipinasPhilsysCardNumber.validate(typed) # => nil
PublicProjects::PilipinasPhilsysCardNumber.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/pilipinas_philsys_card_number"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::PilipinasPhilsysCardNumber.validate("§234-5678-9012-3456")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/pilipinas_philsys_card_number"

number = PublicProjects::PilipinasPhilsysCardNumber::Identifier.parse("1234-5678-9012-3456")
number.value # => "1234567890123456"
number.to_s # => "1234567890123456"
"stored #{number.value.length} characters" # => "stored 16 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/pilipinas_philsys_card_number"

PublicProjects::PilipinasPhilsysCardNumber.compact("1234-5678-9012-3456") # => "1234567890123456"
```

### 5. Check many values at once

```ruby
require "publicprojects/pilipinas_philsys_card_number"

inputs = ["1234-5678-9012-3456", "§234-5678-9012-3456", ""]
inputs.select { |value| PublicProjects::PilipinasPhilsysCardNumber.valid?(value) } # => ["1234-5678-9012-3456"]
inputs.count { |value| PublicProjects::PilipinasPhilsysCardNumber.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/pilipinas_philsys_card_number"

error =
  begin
    PublicProjects::PilipinasPhilsysCardNumber::Identifier.parse("§234-5678-9012-3456")
  rescue PublicProjects::PilipinasPhilsysCardNumber::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::PilipinasPhilsysCardNumber.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::PilipinasPhilsysCardNumber::Identifier.try_parse("§234-5678-9012-3456") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234-5678-9012-3456` | `nil` |
| `123456789012` | `:length` |
| `§234-5678-9012-3456` | `:characters` |

## Format

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

## Validation rules

Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234-5678-9012-3456` |
| `:length` | too few or too many characters once separators are removed | `123456789012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::PilipinasPhilsysCardNumber.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::PilipinasPhilsysCardNumber.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::PilipinasPhilsysCardNumber.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::PilipinasPhilsysCardNumber.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::PilipinasPhilsysCardNumber::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::PilipinasPhilsysCardNumber::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::PilipinasPhilsysCardNumber::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `pilipinas-philsys-card-number` for every input.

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

- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)
- [Specification](spec/index.md)
- Lily Design System `pilipinas-philsys-card-number-input` and `pilipinas-philsys-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
