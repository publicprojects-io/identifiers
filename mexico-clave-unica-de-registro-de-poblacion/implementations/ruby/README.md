# mexico-clave-unica-de-registro-de-poblacion-with-ruby

Validate the **Unique Population Registry Code (CURP)** of **Mexico** — Clave Única de Registro de Población (CURP) (México) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`mexico-clave-unica-de-registro-de-poblacion`](https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

**Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

| | |
|---|---|
| Country | Mexico (México), ISO 3166 code `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-mexico-clave-unica-de-registro-de-poblacion
```

Or in a Gemfile:

```ruby
gem "publicprojects-mexico-clave-unica-de-registro-de-poblacion"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"`; everything lives in the module `PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"

# A well-formed value passes.
PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00") # => nil
PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.valid?("GODE561231HDFRRN00") # => true

# A malformed value fails with the rule it broke.
PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.validate("§ODE561231HDFRRN00") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"

typed = "GODE561231HDFRRN00"
PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.validate(typed) # => nil
PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.validate("§ODE561231HDFRRN00")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"

number = PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion::Identifier.parse("GODE561231HDFRRN00")
number.value # => "GODE561231HDFRRN00"
number.to_s # => "GODE561231HDFRRN00"
"stored #{number.value.length} characters" # => "stored 18 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"

PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00") # => "GODE561231HDFRRN00"
```

### 5. Check many values at once

```ruby
require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"

inputs = ["GODE561231HDFRRN00", "§ODE561231HDFRRN00", ""]
inputs.select { |value| PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.valid?(value) } # => ["GODE561231HDFRRN00"]
inputs.count { |value| PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"

error =
  begin
    PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion::Identifier.parse("§ODE561231HDFRRN00")
  rescue PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion::Identifier.try_parse("§ODE561231HDFRRN00") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `GODE561231HDFRRN00` | `nil` |
| `HEGG560427MVZRRL04` | `nil` |
| `GODE561231HDFRRN0` | `:length` |
| `0ODE561231HDFRRN00` | `:structure` |
| `GODE560231HDFRRN00` | `:date` |
| `AODE561231HDFRRN00` | `:checksum` |
| `GODE560229XDFRRN04` | `nil` |
| `GODE561231ÑDFRRN00` | `:structure` |
| `GODE561231ZDFRRN00` | `:structure` |
| `§ODE561231HDFRRN00` | `:characters` |

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Validation rules

Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ODE561231HDFRRN00` |
| `:length` | too few or too many characters once separators are removed | `GODE561231HDFRRN0` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0ODE561231HDFRRN00` |
| `:date` | the embedded date of birth is not a real calendar date | `GODE560231HDFRRN00` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `AODE561231HDFRRN00` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `mexico-clave-unica-de-registro-de-poblacion` for every input.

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

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- [Specification](spec/index.md)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
