# argentina-codigo-unico-de-identificacion-laboral-with-ruby

Validate the **Unique Labour Identification Code (CUIL)** of **Argentina** — Código Único de Identificación Laboral (CUIL) (Argentina) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust): same rules, same results.

## Introduction

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

**Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

| | |
|---|---|
| Country | Argentina, ISO 3166 code `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-argentina-codigo-unico-de-identificacion-laboral
```

Or in a Gemfile:

```ruby
gem "publicprojects-argentina-codigo-unico-de-identificacion-laboral"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/argentina_codigo_unico_de_identificacion_laboral"`; everything lives in the module `PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/argentina_codigo_unico_de_identificacion_laboral"

# A well-formed value passes.
PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("20-12345678-6") # => nil
PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.valid?("20-12345678-6") # => true

# A malformed value fails with the rule it broke.
PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("§0-12345678-6") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/argentina_codigo_unico_de_identificacion_laboral"

typed = "20-12345678-6"
PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(typed) # => nil
PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/argentina_codigo_unico_de_identificacion_laboral"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("§0-12345678-6")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/argentina_codigo_unico_de_identificacion_laboral"

number = PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral::Identifier.parse("20-12345678-6")
number.value # => "20123456786"
number.to_s # => "20123456786"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/argentina_codigo_unico_de_identificacion_laboral"

PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6") # => "20123456786"
```

### 5. Check many values at once

```ruby
require "publicprojects/argentina_codigo_unico_de_identificacion_laboral"

inputs = ["20-12345678-6", "§0-12345678-6", ""]
inputs.select { |value| PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.valid?(value) } # => ["20-12345678-6"]
inputs.count { |value| PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/argentina_codigo_unico_de_identificacion_laboral"

error =
  begin
    PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral::Identifier.parse("§0-12345678-6")
  rescue PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral::Identifier.try_parse("§0-12345678-6") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `20-12345678-6` | `nil` |
| `2012345678` | `:length` |
| `00123456786` | `:structure` |
| `30123456786` | `:checksum` |
| `§0-12345678-6` | `:characters` |

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Validation rules

Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0-12345678-6` |
| `:length` | too few or too many characters once separators are removed | `2012345678` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00123456786` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `30123456786` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::ArgentinaCodigoUnicoDeIdentificacionLaboral::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `argentina-codigo-unico-de-identificacion-laboral` for every input.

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

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- [Specification](spec/index.md)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
