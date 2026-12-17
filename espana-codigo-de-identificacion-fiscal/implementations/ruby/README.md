# espana-codigo-de-identificacion-fiscal-with-ruby

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-espana-codigo-de-identificacion-fiscal
```

Or in a Gemfile:

```ruby
gem "publicprojects-espana-codigo-de-identificacion-fiscal"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/espana_codigo_de_identificacion_fiscal"`; everything lives in the module `PublicProjects::EspanaCodigoDeIdentificacionFiscal`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/espana_codigo_de_identificacion_fiscal"

# A well-formed value passes.
PublicProjects::EspanaCodigoDeIdentificacionFiscal.validate("12345678Z") # => nil
PublicProjects::EspanaCodigoDeIdentificacionFiscal.valid?("12345678Z") # => true

# A malformed value fails with the rule it broke.
PublicProjects::EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/espana_codigo_de_identificacion_fiscal"

typed = "12345678Z"
PublicProjects::EspanaCodigoDeIdentificacionFiscal.validate(typed) # => nil
PublicProjects::EspanaCodigoDeIdentificacionFiscal.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/espana_codigo_de_identificacion_fiscal"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/espana_codigo_de_identificacion_fiscal"

number = PublicProjects::EspanaCodigoDeIdentificacionFiscal::Identifier.parse("12345678Z")
number.value # => "12345678Z"
number.to_s # => "12345678Z"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/espana_codigo_de_identificacion_fiscal"

PublicProjects::EspanaCodigoDeIdentificacionFiscal.compact("12345678Z") # => "12345678Z"
```

### 5. Check many values at once

```ruby
require "publicprojects/espana_codigo_de_identificacion_fiscal"

inputs = ["12345678Z", "§2345678Z", ""]
inputs.select { |value| PublicProjects::EspanaCodigoDeIdentificacionFiscal.valid?(value) } # => ["12345678Z"]
inputs.count { |value| PublicProjects::EspanaCodigoDeIdentificacionFiscal.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/espana_codigo_de_identificacion_fiscal"

error =
  begin
    PublicProjects::EspanaCodigoDeIdentificacionFiscal::Identifier.parse("§2345678Z")
  rescue PublicProjects::EspanaCodigoDeIdentificacionFiscal::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::EspanaCodigoDeIdentificacionFiscal.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::EspanaCodigoDeIdentificacionFiscal::Identifier.try_parse("§2345678Z") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678Z` | `nil` |
| `00000000T` | `nil` |
| `00000022E` | `nil` |
| `12345678A` | `:checksum` |
| `12345678U` | `:checksum` |
| `1234567Z` | `:length` |
| `12345678z` | `:characters` |
| `X2345678Z` | `:structure` |
| `99111222J` | `nil` |
| `99111222M` | `:checksum` |
| `§2345678Z` | `:characters` |

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Validation rules

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678z` |
| `:length` | too few or too many characters once separators are removed | `1234567Z` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `X2345678Z` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `12345678A` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::EspanaCodigoDeIdentificacionFiscal.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::EspanaCodigoDeIdentificacionFiscal.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::EspanaCodigoDeIdentificacionFiscal.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::EspanaCodigoDeIdentificacionFiscal.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::EspanaCodigoDeIdentificacionFiscal::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::EspanaCodigoDeIdentificacionFiscal::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::EspanaCodigoDeIdentificacionFiscal::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `espana-codigo-de-identificacion-fiscal` for every input.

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

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- [Specification](spec/index.md)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
