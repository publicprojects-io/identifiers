# espana-tarjeta-sanitaria-individual-with-ruby

Validate the **Individual Health Card (TSI)** of **Spain** — Tarjeta Sanitaria Individual (TSI) (España) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`espana-tarjeta-sanitaria-individual`](https://github.com/publicprojects-io/espana-tarjeta-sanitaria-individual/tree/main/implementations/rust): same rules, same results.

## Introduction

Individual health card issued by the autonomous regional health administrations and INGESA, linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de Salud) and valid throughout Spain's National Health System.

**Where to find it:** Plastic Tarjeta Sanitaria Individual card issued by the regional health service, prescriptions, hospital identity bands, and the Mi Carpeta Ciudadana portal.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Individual Health Card (TSI) |
| Native name | Tarjeta Sanitaria Individual (TSI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-espana-tarjeta-sanitaria-individual
```

Or in a Gemfile:

```ruby
gem "publicprojects-espana-tarjeta-sanitaria-individual"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/espana_tarjeta_sanitaria_individual"`; everything lives in the module `PublicProjects::EspanaTarjetaSanitariaIndividual`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/espana_tarjeta_sanitaria_individual"

# A well-formed value passes.
PublicProjects::EspanaTarjetaSanitariaIndividual.validate("BBBB12345678") # => nil
PublicProjects::EspanaTarjetaSanitariaIndividual.valid?("BBBB12345678") # => true

# A malformed value fails with the rule it broke.
PublicProjects::EspanaTarjetaSanitariaIndividual.validate("§BBB12345678") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/espana_tarjeta_sanitaria_individual"

typed = "BBBB12345678"
PublicProjects::EspanaTarjetaSanitariaIndividual.validate(typed) # => nil
PublicProjects::EspanaTarjetaSanitariaIndividual.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/espana_tarjeta_sanitaria_individual"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::EspanaTarjetaSanitariaIndividual.validate("§BBB12345678")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/espana_tarjeta_sanitaria_individual"

number = PublicProjects::EspanaTarjetaSanitariaIndividual::Identifier.parse("BBBB12345678")
number.value # => "BBBB12345678"
number.to_s # => "BBBB12345678"
"stored #{number.value.length} characters" # => "stored 12 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/espana_tarjeta_sanitaria_individual"

PublicProjects::EspanaTarjetaSanitariaIndividual.compact("BBBB12345678") # => "BBBB12345678"
```

### 5. Check many values at once

```ruby
require "publicprojects/espana_tarjeta_sanitaria_individual"

inputs = ["BBBB12345678", "§BBB12345678", ""]
inputs.select { |value| PublicProjects::EspanaTarjetaSanitariaIndividual.valid?(value) } # => ["BBBB12345678"]
inputs.count { |value| PublicProjects::EspanaTarjetaSanitariaIndividual.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/espana_tarjeta_sanitaria_individual"

error =
  begin
    PublicProjects::EspanaTarjetaSanitariaIndividual::Identifier.parse("§BBB12345678")
  rescue PublicProjects::EspanaTarjetaSanitariaIndividual::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::EspanaTarjetaSanitariaIndividual.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::EspanaTarjetaSanitariaIndividual::Identifier.try_parse("§BBB12345678") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `BBBB12345678` | `nil` |
| `00000000000000000000` | `:length` |
| `§BBB12345678` | `:characters` |

## Format

8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS code is 16 characters).

## Validation rules

Upper-case letters and digits. Each regional health service issues its own layout (the national CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is published, so only the characters and a length of 8 to 16 are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BBB12345678` |
| `:length` | too few or too many characters once separators are removed | `00000000000000000000` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::EspanaTarjetaSanitariaIndividual.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::EspanaTarjetaSanitariaIndividual.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::EspanaTarjetaSanitariaIndividual.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::EspanaTarjetaSanitariaIndividual.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::EspanaTarjetaSanitariaIndividual::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::EspanaTarjetaSanitariaIndividual::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::EspanaTarjetaSanitariaIndividual::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `espana-tarjeta-sanitaria-individual` for every input.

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

- [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)
- [Specification](spec/index.md)
- Lily Design System `espana-tarjeta-sanitaria-individual-input` and `espana-tarjeta-sanitaria-individual-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
