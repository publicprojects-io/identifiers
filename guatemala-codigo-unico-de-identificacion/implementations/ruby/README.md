# guatemala-codigo-unico-de-identificacion-with-ruby

Validate the **Unique Identification Code (CUI)** of **Guatemala** — Código Único de Identificación (CUI) (Guatemala) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`guatemala-codigo-unico-de-identificacion`](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

**Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI) issued by RENAP, and given at birth registration.

| | |
|---|---|
| Country | Guatemala, ISO 3166 code `GT` |
| Identifier | Unique Identification Code (CUI) |
| Native name | Código Único de Identificación (CUI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-guatemala-codigo-unico-de-identificacion
```

Or in a Gemfile:

```ruby
gem "publicprojects-guatemala-codigo-unico-de-identificacion"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/guatemala_codigo_unico_de_identificacion"`; everything lives in the module `PublicProjects::GuatemalaCodigoUnicoDeIdentificacion`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/guatemala_codigo_unico_de_identificacion"

# A well-formed value passes.
PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.validate("2643 13860 0101") # => nil
PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.valid?("2643 13860 0101") # => true

# A malformed value fails with the rule it broke.
PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.validate("§643 13860 0101") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/guatemala_codigo_unico_de_identificacion"

typed = "2643 13860 0101"
PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.validate(typed) # => nil
PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/guatemala_codigo_unico_de_identificacion"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.validate("§643 13860 0101")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/guatemala_codigo_unico_de_identificacion"

number = PublicProjects::GuatemalaCodigoUnicoDeIdentificacion::Identifier.parse("2643 13860 0101")
number.value # => "2643138600101"
number.to_s # => "2643138600101"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/guatemala_codigo_unico_de_identificacion"

PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.compact("2643 13860 0101") # => "2643138600101"
```

### 5. Check many values at once

```ruby
require "publicprojects/guatemala_codigo_unico_de_identificacion"

inputs = ["2643 13860 0101", "§643 13860 0101", ""]
inputs.select { |value| PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.valid?(value) } # => ["2643 13860 0101"]
inputs.count { |value| PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/guatemala_codigo_unico_de_identificacion"

error =
  begin
    PublicProjects::GuatemalaCodigoUnicoDeIdentificacion::Identifier.parse("§643 13860 0101")
  rescue PublicProjects::GuatemalaCodigoUnicoDeIdentificacion::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::GuatemalaCodigoUnicoDeIdentificacion::Identifier.try_parse("§643 13860 0101") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2643 13860 0101` | `nil` |
| `2643138602301` | `:structure` |
| `2643138600118` | `:structure` |
| `2643138600117` | `nil` |
| `264313860010` | `:length` |
| `§643 13860 0101` | `:characters` |

## Format

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

## Validation rules

Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the department and the municipality are checked, not the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§643 13860 0101` |
| `:length` | too few or too many characters once separators are removed | `264313860010` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `2643138602301` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::GuatemalaCodigoUnicoDeIdentificacion.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::GuatemalaCodigoUnicoDeIdentificacion::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::GuatemalaCodigoUnicoDeIdentificacion::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::GuatemalaCodigoUnicoDeIdentificacion::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `guatemala-codigo-unico-de-identificacion` for every input.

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

- [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)
- [Specification](spec/index.md)
- Lily Design System `guatemala-codigo-unico-de-identificacion-input` and `guatemala-codigo-unico-de-identificacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
