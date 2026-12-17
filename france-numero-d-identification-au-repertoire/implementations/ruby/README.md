# france-numero-d-identification-au-repertoire-with-ruby

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-france-numero-d-identification-au-repertoire
```

Or in a Gemfile:

```ruby
gem "publicprojects-france-numero-d-identification-au-repertoire"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/france_numero_d_identification_au_repertoire"`; everything lives in the module `PublicProjects::FranceNumeroDIdentificationAuRepertoire`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/france_numero_d_identification_au_repertoire"

# A well-formed value passes.
PublicProjects::FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38") # => nil
PublicProjects::FranceNumeroDIdentificationAuRepertoire.valid?("2 55 08 14 168 025 38") # => true

# A malformed value fails with the rule it broke.
PublicProjects::FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/france_numero_d_identification_au_repertoire"

typed = "2 55 08 14 168 025 38"
PublicProjects::FranceNumeroDIdentificationAuRepertoire.validate(typed) # => nil
PublicProjects::FranceNumeroDIdentificationAuRepertoire.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/france_numero_d_identification_au_repertoire"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/france_numero_d_identification_au_repertoire"

number = PublicProjects::FranceNumeroDIdentificationAuRepertoire::Identifier.parse("2 55 08 14 168 025 38")
number.value # => "255081416802538"
number.to_s # => "255081416802538"
"stored #{number.value.length} characters" # => "stored 15 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/france_numero_d_identification_au_repertoire"

PublicProjects::FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38") # => "255081416802538"
```

### 5. Check many values at once

```ruby
require "publicprojects/france_numero_d_identification_au_repertoire"

inputs = ["2 55 08 14 168 025 38", "§ 55 08 14 168 025 38", ""]
inputs.select { |value| PublicProjects::FranceNumeroDIdentificationAuRepertoire.valid?(value) } # => ["2 55 08 14 168 025 38"]
inputs.count { |value| PublicProjects::FranceNumeroDIdentificationAuRepertoire.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/france_numero_d_identification_au_repertoire"

error =
  begin
    PublicProjects::FranceNumeroDIdentificationAuRepertoire::Identifier.parse("§ 55 08 14 168 025 38")
  rescue PublicProjects::FranceNumeroDIdentificationAuRepertoire::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::FranceNumeroDIdentificationAuRepertoire.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::FranceNumeroDIdentificationAuRepertoire::Identifier.try_parse("§ 55 08 14 168 025 38") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `nil` |
| `185072C12345600` | `:characters` |
| `1850775123456` | `:length` |
| `1850775123456x1` | `:characters` |
| `A55081416802538` | `:structure` |
| `055081416802538` | `:checksum` |
| `§ 55 08 14 168 025 38` | `:characters` |

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `:length` | too few or too many characters once separators are removed | `1850775123456` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::FranceNumeroDIdentificationAuRepertoire.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::FranceNumeroDIdentificationAuRepertoire.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::FranceNumeroDIdentificationAuRepertoire.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::FranceNumeroDIdentificationAuRepertoire.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::FranceNumeroDIdentificationAuRepertoire::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::FranceNumeroDIdentificationAuRepertoire::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::FranceNumeroDIdentificationAuRepertoire::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `france-numero-d-identification-au-repertoire` for every input.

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

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
