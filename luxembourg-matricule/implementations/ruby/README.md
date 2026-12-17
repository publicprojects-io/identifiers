# luxembourg-matricule-with-ruby

Validate the **National Identification Number (Matricule)** of **Luxembourg** — Numéro d'Identification Nationale (Matricule) (Luxembourg) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`luxembourg-matricule`](https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

| | |
|---|---|
| Country | Luxembourg, ISO 3166 code `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-luxembourg-matricule
```

Or in a Gemfile:

```ruby
gem "publicprojects-luxembourg-matricule"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/luxembourg_matricule"`; everything lives in the module `PublicProjects::LuxembourgMatricule`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/luxembourg_matricule"

# A well-formed value passes.
PublicProjects::LuxembourgMatricule.validate("1893 1201 05732") # => nil
PublicProjects::LuxembourgMatricule.valid?("1893 1201 05732") # => true

# A malformed value fails with the rule it broke.
PublicProjects::LuxembourgMatricule.validate("§893 1201 05732") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/luxembourg_matricule"

typed = "1893 1201 05732"
PublicProjects::LuxembourgMatricule.validate(typed) # => nil
PublicProjects::LuxembourgMatricule.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/luxembourg_matricule"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::LuxembourgMatricule.validate("§893 1201 05732")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/luxembourg_matricule"

number = PublicProjects::LuxembourgMatricule::Identifier.parse("1893 1201 05732")
number.value # => "1893120105732"
number.to_s # => "1893120105732"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/luxembourg_matricule"

PublicProjects::LuxembourgMatricule.compact("1893 1201 05732") # => "1893120105732"
```

### 5. Check many values at once

```ruby
require "publicprojects/luxembourg_matricule"

inputs = ["1893 1201 05732", "§893 1201 05732", ""]
inputs.select { |value| PublicProjects::LuxembourgMatricule.valid?(value) } # => ["1893 1201 05732"]
inputs.count { |value| PublicProjects::LuxembourgMatricule.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/luxembourg_matricule"

error =
  begin
    PublicProjects::LuxembourgMatricule::Identifier.parse("§893 1201 05732")
  rescue PublicProjects::LuxembourgMatricule::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::LuxembourgMatricule.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::LuxembourgMatricule::Identifier.try_parse("§893 1201 05732") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1893 1201 05732` | `nil` |
| `1893120105742` | `:checksum` |
| `1893120105733` | `:checksum` |
| `1893130105732` | `:date` |
| `189312010573` | `:length` |
| `§893 1201 05732` | `:characters` |

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Validation rules

Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§893 1201 05732` |
| `:length` | too few or too many characters once separators are removed | `189312010573` |
| `:date` | the embedded date of birth is not a real calendar date | `1893130105732` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1893120105742` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::LuxembourgMatricule.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::LuxembourgMatricule.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::LuxembourgMatricule.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::LuxembourgMatricule.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::LuxembourgMatricule::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::LuxembourgMatricule::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::LuxembourgMatricule::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `luxembourg-matricule` for every input.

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

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- [Specification](spec/index.md)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
