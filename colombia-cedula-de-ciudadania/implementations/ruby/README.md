# colombia-cedula-de-ciudadania-with-ruby

Validate the **Citizenship Card Number** of **Colombia** — Cédula de Ciudadanía (Colombia) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`colombia-cedula-de-ciudadania`](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania/tree/main/implementations/rust): same rules, same results.

## Introduction

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

**Where to find it:** Printed on the Cédula de Ciudadanía issued by the Registraduría Nacional del Estado Civil, and asked for by EPS health-insurance providers, banks and government services.

| | |
|---|---|
| Country | Colombia, ISO 3166 code `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-colombia-cedula-de-ciudadania
```

Or in a Gemfile:

```ruby
gem "publicprojects-colombia-cedula-de-ciudadania"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/colombia_cedula_de_ciudadania"`; everything lives in the module `PublicProjects::ColombiaCedulaDeCiudadania`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/colombia_cedula_de_ciudadania"

# A well-formed value passes.
PublicProjects::ColombiaCedulaDeCiudadania.validate("1.020.304.050") # => nil
PublicProjects::ColombiaCedulaDeCiudadania.valid?("1.020.304.050") # => true

# A malformed value fails with the rule it broke.
PublicProjects::ColombiaCedulaDeCiudadania.validate("§.020.304.050") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/colombia_cedula_de_ciudadania"

typed = "1.020.304.050"
PublicProjects::ColombiaCedulaDeCiudadania.validate(typed) # => nil
PublicProjects::ColombiaCedulaDeCiudadania.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/colombia_cedula_de_ciudadania"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::ColombiaCedulaDeCiudadania.validate("§.020.304.050")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/colombia_cedula_de_ciudadania"

number = PublicProjects::ColombiaCedulaDeCiudadania::Identifier.parse("1.020.304.050")
number.value # => "1020304050"
number.to_s # => "1020304050"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/colombia_cedula_de_ciudadania"

PublicProjects::ColombiaCedulaDeCiudadania.compact("1.020.304.050") # => "1020304050"
```

### 5. Check many values at once

```ruby
require "publicprojects/colombia_cedula_de_ciudadania"

inputs = ["1.020.304.050", "§.020.304.050", ""]
inputs.select { |value| PublicProjects::ColombiaCedulaDeCiudadania.valid?(value) } # => ["1.020.304.050"]
inputs.count { |value| PublicProjects::ColombiaCedulaDeCiudadania.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/colombia_cedula_de_ciudadania"

error =
  begin
    PublicProjects::ColombiaCedulaDeCiudadania::Identifier.parse("§.020.304.050")
  rescue PublicProjects::ColombiaCedulaDeCiudadania::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::ColombiaCedulaDeCiudadania.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::ColombiaCedulaDeCiudadania::Identifier.try_parse("§.020.304.050") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1.020.304.050` | `nil` |
| `10203040500` | `:length` |
| `§.020.304.050` | `:characters` |

## Format

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

## Validation rules

Six to ten digits, usually written with dots as thousands separators. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§.020.304.050` |
| `:length` | too few or too many characters once separators are removed | `10203040500` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::ColombiaCedulaDeCiudadania.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::ColombiaCedulaDeCiudadania.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::ColombiaCedulaDeCiudadania.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::ColombiaCedulaDeCiudadania.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::ColombiaCedulaDeCiudadania::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::ColombiaCedulaDeCiudadania::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::ColombiaCedulaDeCiudadania::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `colombia-cedula-de-ciudadania` for every input.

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

- [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `colombia-cedula-de-ciudadania-input` and `colombia-cedula-de-ciudadania-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
