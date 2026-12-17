# eire-individual-health-identifier-with-ruby

Validate the **Individual Health Identifier (IHI)** of **Eire** — Individual Health Identifier (IHI) (Éire / Eire) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`eire-individual-health-identifier`](https://github.com/publicprojects-io/eire-individual-health-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

**Where to find it:** HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

| | |
|---|---|
| Country | Eire (Éire / Eire), ISO 3166 code `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-eire-individual-health-identifier
```

Or in a Gemfile:

```ruby
gem "publicprojects-eire-individual-health-identifier"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/eire_individual_health_identifier"`; everything lives in the module `PublicProjects::EireIndividualHealthIdentifier`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/eire_individual_health_identifier"

# A well-formed value passes.
PublicProjects::EireIndividualHealthIdentifier.validate("1234567890") # => nil
PublicProjects::EireIndividualHealthIdentifier.valid?("1234567890") # => true

# A malformed value fails with the rule it broke.
PublicProjects::EireIndividualHealthIdentifier.validate("§234567890") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/eire_individual_health_identifier"

typed = "1234567890"
PublicProjects::EireIndividualHealthIdentifier.validate(typed) # => nil
PublicProjects::EireIndividualHealthIdentifier.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/eire_individual_health_identifier"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::EireIndividualHealthIdentifier.validate("§234567890")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/eire_individual_health_identifier"

number = PublicProjects::EireIndividualHealthIdentifier::Identifier.parse("1234567890")
number.value # => "1234567890"
number.to_s # => "1234567890"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/eire_individual_health_identifier"

PublicProjects::EireIndividualHealthIdentifier.compact("1234567890") # => "1234567890"
```

### 5. Check many values at once

```ruby
require "publicprojects/eire_individual_health_identifier"

inputs = ["1234567890", "§234567890", ""]
inputs.select { |value| PublicProjects::EireIndividualHealthIdentifier.valid?(value) } # => ["1234567890"]
inputs.count { |value| PublicProjects::EireIndividualHealthIdentifier.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/eire_individual_health_identifier"

error =
  begin
    PublicProjects::EireIndividualHealthIdentifier::Identifier.parse("§234567890")
  rescue PublicProjects::EireIndividualHealthIdentifier::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::EireIndividualHealthIdentifier.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::EireIndividualHealthIdentifier::Identifier.try_parse("§234567890") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234567890` | `nil` |
| `123456789` | `:length` |
| `§234567890` | `:characters` |

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Validation rules

Ten digits. The Health Service Executive does not publish a check algorithm.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234567890` |
| `:length` | too few or too many characters once separators are removed | `123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::EireIndividualHealthIdentifier.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::EireIndividualHealthIdentifier.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::EireIndividualHealthIdentifier.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::EireIndividualHealthIdentifier.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::EireIndividualHealthIdentifier::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::EireIndividualHealthIdentifier::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::EireIndividualHealthIdentifier::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `eire-individual-health-identifier` for every input.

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

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- [Specification](spec/index.md)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
