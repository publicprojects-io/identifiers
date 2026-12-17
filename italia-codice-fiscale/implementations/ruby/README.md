# italia-codice-fiscale-with-ruby

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-italia-codice-fiscale
```

Or in a Gemfile:

```ruby
gem "publicprojects-italia-codice-fiscale"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/italia_codice_fiscale"`; everything lives in the module `PublicProjects::ItaliaCodiceFiscale`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/italia_codice_fiscale"

# A well-formed value passes.
PublicProjects::ItaliaCodiceFiscale.validate("RSSMRA85T10A562S") # => nil
PublicProjects::ItaliaCodiceFiscale.valid?("RSSMRA85T10A562S") # => true

# A malformed value fails with the rule it broke.
PublicProjects::ItaliaCodiceFiscale.validate("§SSMRA85T10A562S") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/italia_codice_fiscale"

typed = "RSSMRA85T10A562S"
PublicProjects::ItaliaCodiceFiscale.validate(typed) # => nil
PublicProjects::ItaliaCodiceFiscale.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/italia_codice_fiscale"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::ItaliaCodiceFiscale.validate("§SSMRA85T10A562S")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/italia_codice_fiscale"

number = PublicProjects::ItaliaCodiceFiscale::Identifier.parse("RSSMRA85T10A562S")
number.value # => "RSSMRA85T10A562S"
number.to_s # => "RSSMRA85T10A562S"
"stored #{number.value.length} characters" # => "stored 16 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/italia_codice_fiscale"

PublicProjects::ItaliaCodiceFiscale.compact("RSSMRA85T10A562S") # => "RSSMRA85T10A562S"
```

### 5. Check many values at once

```ruby
require "publicprojects/italia_codice_fiscale"

inputs = ["RSSMRA85T10A562S", "§SSMRA85T10A562S", ""]
inputs.select { |value| PublicProjects::ItaliaCodiceFiscale.valid?(value) } # => ["RSSMRA85T10A562S"]
inputs.count { |value| PublicProjects::ItaliaCodiceFiscale.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/italia_codice_fiscale"

error =
  begin
    PublicProjects::ItaliaCodiceFiscale::Identifier.parse("§SSMRA85T10A562S")
  rescue PublicProjects::ItaliaCodiceFiscale::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::ItaliaCodiceFiscale.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::ItaliaCodiceFiscale::Identifier.try_parse("§SSMRA85T10A562S") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `nil` |
| `RSSMRA85T10A562T` | `:checksum` |
| `RSSMRA85F10A562S` | `:date` |
| `RSSMRA85T32A562S` | `:date` |
| `1SSMRA85T10A562S` | `:structure` |
| `RSSMRA85T10A562` | `:length` |
| `rssmra85t10a562s` | `:characters` |
| `RSSMRA62B25E205I` | `nil` |
| `RSSMRA62B25E205Y` | `:checksum` |
| `RSSMRA85T50A562W` | `nil` |
| `RSSMRA85T10A56NH` | `nil` |
| `RSSMRA85G10A562S` | `:date` |
| `RSSMRA85B70A562S` | `:date` |
| `RSSMRA85T101562S` | `:structure` |
| `§SSMRA85T10A562S` | `:characters` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `:length` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `:date` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::ItaliaCodiceFiscale.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::ItaliaCodiceFiscale.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::ItaliaCodiceFiscale.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::ItaliaCodiceFiscale.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::ItaliaCodiceFiscale::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::ItaliaCodiceFiscale::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::ItaliaCodiceFiscale::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
