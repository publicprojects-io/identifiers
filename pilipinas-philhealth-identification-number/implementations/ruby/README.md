# pilipinas-philhealth-identification-number-with-ruby

Validate the **PhilHealth Identification Number (PIN)** of **Philippines** — PhilHealth Identification Number (PIN) (Pilipinas) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`pilipinas-philhealth-identification-number`](https://github.com/publicprojects-io/pilipinas-philhealth-identification-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit algorithm; correctness is confirmed against PhilHealth's own membership records.

**Where to find it:** Printed on the PhilHealth Member Data Record (MDR) and ID card, and shown in the PhilHealth mobile app and online member portal.

| | |
|---|---|
| Country | Philippines (Pilipinas), ISO 3166 code `PH` |
| Identifier | PhilHealth Identification Number (PIN) |
| Native name | PhilHealth Identification Number (PIN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-pilipinas-philhealth-identification-number
```

Or in a Gemfile:

```ruby
gem "publicprojects-pilipinas-philhealth-identification-number"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/pilipinas_philhealth_identification_number"`; everything lives in the module `PublicProjects::PilipinasPhilhealthIdentificationNumber`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/pilipinas_philhealth_identification_number"

# A well-formed value passes.
PublicProjects::PilipinasPhilhealthIdentificationNumber.validate("12-345678901-2") # => nil
PublicProjects::PilipinasPhilhealthIdentificationNumber.valid?("12-345678901-2") # => true

# A malformed value fails with the rule it broke.
PublicProjects::PilipinasPhilhealthIdentificationNumber.validate("§2-345678901-2") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/pilipinas_philhealth_identification_number"

typed = "12-345678901-2"
PublicProjects::PilipinasPhilhealthIdentificationNumber.validate(typed) # => nil
PublicProjects::PilipinasPhilhealthIdentificationNumber.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/pilipinas_philhealth_identification_number"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::PilipinasPhilhealthIdentificationNumber.validate("§2-345678901-2")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/pilipinas_philhealth_identification_number"

number = PublicProjects::PilipinasPhilhealthIdentificationNumber::Identifier.parse("12-345678901-2")
number.value # => "123456789012"
number.to_s # => "123456789012"
"stored #{number.value.length} characters" # => "stored 12 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/pilipinas_philhealth_identification_number"

PublicProjects::PilipinasPhilhealthIdentificationNumber.compact("12-345678901-2") # => "123456789012"
```

### 5. Check many values at once

```ruby
require "publicprojects/pilipinas_philhealth_identification_number"

inputs = ["12-345678901-2", "§2-345678901-2", ""]
inputs.select { |value| PublicProjects::PilipinasPhilhealthIdentificationNumber.valid?(value) } # => ["12-345678901-2"]
inputs.count { |value| PublicProjects::PilipinasPhilhealthIdentificationNumber.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/pilipinas_philhealth_identification_number"

error =
  begin
    PublicProjects::PilipinasPhilhealthIdentificationNumber::Identifier.parse("§2-345678901-2")
  rescue PublicProjects::PilipinasPhilhealthIdentificationNumber::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::PilipinasPhilhealthIdentificationNumber.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::PilipinasPhilhealthIdentificationNumber::Identifier.try_parse("§2-345678901-2") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12-345678901-2` | `nil` |
| `12345678901` | `:length` |
| `§2-345678901-2` | `:characters` |

## Format

Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit algorithm; correctness is confirmed against PhilHealth's own membership records.

## Validation rules

Twelve digits. PhilHealth publishes no check-digit algorithm; a number is confirmed only against its membership records.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2-345678901-2` |
| `:length` | too few or too many characters once separators are removed | `12345678901` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::PilipinasPhilhealthIdentificationNumber.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::PilipinasPhilhealthIdentificationNumber.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::PilipinasPhilhealthIdentificationNumber.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::PilipinasPhilhealthIdentificationNumber.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::PilipinasPhilhealthIdentificationNumber::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::PilipinasPhilhealthIdentificationNumber::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::PilipinasPhilhealthIdentificationNumber::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `pilipinas-philhealth-identification-number` for every input.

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

- [PhilHealth](https://en.wikipedia.org/wiki/PhilHealth)
- [Specification](spec/index.md)
- Lily Design System `pilipinas-philhealth-identification-number-input` and `pilipinas-philhealth-identification-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
