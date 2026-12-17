# latvija-personas-kods-with-ruby

Validate the **Personal Code** of **Latvia** — Personas kods (Latvija) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

**Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

| | |
|---|---|
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-latvija-personas-kods
```

Or in a Gemfile:

```ruby
gem "publicprojects-latvija-personas-kods"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/latvija_personas_kods"`; everything lives in the module `PublicProjects::LatvijaPersonasKods`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/latvija_personas_kods"

# A well-formed value passes.
PublicProjects::LatvijaPersonasKods.validate("161175-19997") # => nil
PublicProjects::LatvijaPersonasKods.valid?("161175-19997") # => true

# A malformed value fails with the rule it broke.
PublicProjects::LatvijaPersonasKods.validate("§61175-19997") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/latvija_personas_kods"

typed = "161175-19997"
PublicProjects::LatvijaPersonasKods.validate(typed) # => nil
PublicProjects::LatvijaPersonasKods.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/latvija_personas_kods"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::LatvijaPersonasKods.validate("§61175-19997")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/latvija_personas_kods"

number = PublicProjects::LatvijaPersonasKods::Identifier.parse("161175-19997")
number.value # => "16117519997"
number.to_s # => "16117519997"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/latvija_personas_kods"

PublicProjects::LatvijaPersonasKods.compact("161175-19997") # => "16117519997"
```

### 5. Check many values at once

```ruby
require "publicprojects/latvija_personas_kods"

inputs = ["161175-19997", "§61175-19997", ""]
inputs.select { |value| PublicProjects::LatvijaPersonasKods.valid?(value) } # => ["161175-19997"]
inputs.count { |value| PublicProjects::LatvijaPersonasKods.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/latvija_personas_kods"

error =
  begin
    PublicProjects::LatvijaPersonasKods::Identifier.parse("§61175-19997")
  rescue PublicProjects::LatvijaPersonasKods::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::LatvijaPersonasKods.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::LatvijaPersonasKods::Identifier.try_parse("§61175-19997") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `161175-19997` | `nil` |
| `32123456789` | `nil` |
| `161175-19998` | `:checksum` |
| `311175-19997` | `:date` |
| `161175-39997` | `:structure` |
| `161175-1999` | `:length` |
| `161175-1999x` | `:characters` |
| `32009999999` | `nil` |
| `290200-20017` | `nil` |
| `290200-00017` | `:date` |
| `§61175-19997` | `:characters` |

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Validation rules

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `161175-1999x` |
| `:length` | too few or too many characters once separators are removed | `161175-1999` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `161175-39997` |
| `:date` | the embedded date of birth is not a real calendar date | `311175-19997` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `161175-19998` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::LatvijaPersonasKods.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::LatvijaPersonasKods.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::LatvijaPersonasKods.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::LatvijaPersonasKods.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::LatvijaPersonasKods::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::LatvijaPersonasKods::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::LatvijaPersonasKods::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `latvija-personas-kods` for every input.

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

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- [Specification](spec/index.md)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
