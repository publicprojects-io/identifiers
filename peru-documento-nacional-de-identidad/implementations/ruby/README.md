# peru-documento-nacional-de-identidad-with-ruby

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-peru-documento-nacional-de-identidad
```

Or in a Gemfile:

```ruby
gem "publicprojects-peru-documento-nacional-de-identidad"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/peru_documento_nacional_de_identidad"`; everything lives in the module `PublicProjects::PeruDocumentoNacionalDeIdentidad`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/peru_documento_nacional_de_identidad"

# A well-formed value passes.
PublicProjects::PeruDocumentoNacionalDeIdentidad.validate("10117410-2") # => nil
PublicProjects::PeruDocumentoNacionalDeIdentidad.valid?("10117410-2") # => true

# A malformed value fails with the rule it broke.
PublicProjects::PeruDocumentoNacionalDeIdentidad.validate("§0117410-2") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/peru_documento_nacional_de_identidad"

typed = "10117410-2"
PublicProjects::PeruDocumentoNacionalDeIdentidad.validate(typed) # => nil
PublicProjects::PeruDocumentoNacionalDeIdentidad.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/peru_documento_nacional_de_identidad"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::PeruDocumentoNacionalDeIdentidad.validate("§0117410-2")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/peru_documento_nacional_de_identidad"

number = PublicProjects::PeruDocumentoNacionalDeIdentidad::Identifier.parse("10117410-2")
number.value # => "101174102"
number.to_s # => "101174102"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/peru_documento_nacional_de_identidad"

PublicProjects::PeruDocumentoNacionalDeIdentidad.compact("10117410-2") # => "101174102"
```

### 5. Check many values at once

```ruby
require "publicprojects/peru_documento_nacional_de_identidad"

inputs = ["10117410-2", "§0117410-2", ""]
inputs.select { |value| PublicProjects::PeruDocumentoNacionalDeIdentidad.valid?(value) } # => ["10117410-2"]
inputs.count { |value| PublicProjects::PeruDocumentoNacionalDeIdentidad.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/peru_documento_nacional_de_identidad"

error =
  begin
    PublicProjects::PeruDocumentoNacionalDeIdentidad::Identifier.parse("§0117410-2")
  rescue PublicProjects::PeruDocumentoNacionalDeIdentidad::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::PeruDocumentoNacionalDeIdentidad.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::PeruDocumentoNacionalDeIdentidad::Identifier.try_parse("§0117410-2") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10117410-2` | `nil` |
| `10117410` | `nil` |
| `10117410-G` | `nil` |
| `10117410-3` | `:checksum` |
| `1011741020` | `:length` |
| `§0117410-2` | `:characters` |

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Validation rules

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0117410-2` |
| `:length` | too few or too many characters once separators are removed | `1011741020` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `10117410-3` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::PeruDocumentoNacionalDeIdentidad.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::PeruDocumentoNacionalDeIdentidad.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::PeruDocumentoNacionalDeIdentidad.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::PeruDocumentoNacionalDeIdentidad.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::PeruDocumentoNacionalDeIdentidad::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::PeruDocumentoNacionalDeIdentidad::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::PeruDocumentoNacionalDeIdentidad::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `peru-documento-nacional-de-identidad` for every input.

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

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- [Specification](spec/index.md)
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
