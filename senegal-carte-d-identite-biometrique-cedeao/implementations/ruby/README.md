# senegal-carte-d-identite-biometrique-cedeao-with-ruby

Validate the **ECOWAS Biometric Identity Card Number** of **Senegal** — Numéro de la carte d'identité biométrique CEDEAO (Sénégal) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`senegal-carte-d-identite-biometrique-cedeao`](https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/rust): same rules, same results.

## Introduction

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Where to find it:** Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-senegal-carte-d-identite-biometrique-cedeao
```

Or in a Gemfile:

```ruby
gem "publicprojects-senegal-carte-d-identite-biometrique-cedeao"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"`; everything lives in the module `PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"

# A well-formed value passes.
PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate("1 01 19800115 12345 6") # => nil
PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.valid?("1 01 19800115 12345 6") # => true

# A malformed value fails with the rule it broke.
PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate("§ 01 19800115 12345 6") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"

typed = "1 01 19800115 12345 6"
PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate(typed) # => nil
PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate("§ 01 19800115 12345 6")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"

number = PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Identifier.parse("1 01 19800115 12345 6")
number.value # => "10119800115123456"
number.to_s # => "10119800115123456"
"stored #{number.value.length} characters" # => "stored 17 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"

PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.compact("1 01 19800115 12345 6") # => "10119800115123456"
```

### 5. Check many values at once

```ruby
require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"

inputs = ["1 01 19800115 12345 6", "§ 01 19800115 12345 6", ""]
inputs.select { |value| PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.valid?(value) } # => ["1 01 19800115 12345 6"]
inputs.count { |value| PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"

error =
  begin
    PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Identifier.parse("§ 01 19800115 12345 6")
  rescue PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Identifier.try_parse("§ 01 19800115 12345 6") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `nil` |
| `1011980011512345` | `:length` |
| `30119800115123456` | `:structure` |
| `10119800230123456` | `:date` |
| `21420000229000011` | `nil` |
| `§ 01 19800115 12345 6` | `:characters` |

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Validation rules

Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 01 19800115 12345 6` |
| `:length` | too few or too many characters once separators are removed | `1011980011512345` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `30119800115123456` |
| `:date` | the embedded date of birth is not a real calendar date | `10119800230123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `senegal-carte-d-identite-biometrique-cedeao` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
