# ecuador-cedula-de-identidad-with-ruby

Validate the **Identity Card Number** of **Ecuador** — Cédula de Identidad (Ecuador) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

| | |
|---|---|
| Country | Ecuador, ISO 3166 code `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-ecuador-cedula-de-identidad
```

Or in a Gemfile:

```ruby
gem "publicprojects-ecuador-cedula-de-identidad"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/ecuador_cedula_de_identidad"`; everything lives in the module `PublicProjects::EcuadorCedulaDeIdentidad`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/ecuador_cedula_de_identidad"

# A well-formed value passes.
PublicProjects::EcuadorCedulaDeIdentidad.validate("1710034065") # => nil
PublicProjects::EcuadorCedulaDeIdentidad.valid?("1710034065") # => true

# A malformed value fails with the rule it broke.
PublicProjects::EcuadorCedulaDeIdentidad.validate("§710034065") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/ecuador_cedula_de_identidad"

typed = "1710034065"
PublicProjects::EcuadorCedulaDeIdentidad.validate(typed) # => nil
PublicProjects::EcuadorCedulaDeIdentidad.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/ecuador_cedula_de_identidad"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::EcuadorCedulaDeIdentidad.validate("§710034065")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/ecuador_cedula_de_identidad"

number = PublicProjects::EcuadorCedulaDeIdentidad::Identifier.parse("1710034065")
number.value # => "1710034065"
number.to_s # => "1710034065"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/ecuador_cedula_de_identidad"

PublicProjects::EcuadorCedulaDeIdentidad.compact("1710034065") # => "1710034065"
```

### 5. Check many values at once

```ruby
require "publicprojects/ecuador_cedula_de_identidad"

inputs = ["1710034065", "§710034065", ""]
inputs.select { |value| PublicProjects::EcuadorCedulaDeIdentidad.valid?(value) } # => ["1710034065"]
inputs.count { |value| PublicProjects::EcuadorCedulaDeIdentidad.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/ecuador_cedula_de_identidad"

error =
  begin
    PublicProjects::EcuadorCedulaDeIdentidad::Identifier.parse("§710034065")
  rescue PublicProjects::EcuadorCedulaDeIdentidad::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::EcuadorCedulaDeIdentidad.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::EcuadorCedulaDeIdentidad::Identifier.try_parse("§710034065") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1710034065` | `nil` |
| `1710034066` | `:checksum` |
| `9910034065` | `:structure` |
| `1760034065` | `:structure` |
| `171003406` | `:length` |
| `171003406x` | `:characters` |
| `3010034068` | `nil` |
| `2510034065` | `:structure` |
| `§710034065` | `:characters` |

## Format

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

## Validation rules

Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `171003406x` |
| `:length` | too few or too many characters once separators are removed | `171003406` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `9910034065` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1710034066` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::EcuadorCedulaDeIdentidad.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::EcuadorCedulaDeIdentidad.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::EcuadorCedulaDeIdentidad.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::EcuadorCedulaDeIdentidad.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::EcuadorCedulaDeIdentidad::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::EcuadorCedulaDeIdentidad::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::EcuadorCedulaDeIdentidad::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `ecuador-cedula-de-identidad` for every input.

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

- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)
- [Specification](spec/index.md)
- Lily Design System `ecuador-cedula-de-identidad-input` and `ecuador-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
