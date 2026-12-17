# cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-ruby

Validate the **National Health Service (NHS) Number** of **Wales** — Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) (Cymru) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`cymru-rhif-y-gwasanaeth-iechyd-gwladol`](https://github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit identifier in 3-3-4 format with a Modulus-11 check digit, shared with England and the Isle of Man and issued at birth or on first registration with a GP.

**Where to find it:** NHS Wales medical card, GP correspondence, prescriptions, hospital appointment letters, and the NHS Wales App.

| | |
|---|---|
| Country | Wales (Cymru), ISO 3166 code `GB-CYM` |
| Identifier | National Health Service (NHS) Number |
| Native name | Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-cymru-rhif-y-gwasanaeth-iechyd-gwladol
```

Or in a Gemfile:

```ruby
gem "publicprojects-cymru-rhif-y-gwasanaeth-iechyd-gwladol"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/cymru_rhif_y_gwasanaeth_iechyd_gwladol"`; everything lives in the module `PublicProjects::CymruRhifYGwasanaethIechydGwladol`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/cymru_rhif_y_gwasanaeth_iechyd_gwladol"

# A well-formed value passes.
PublicProjects::CymruRhifYGwasanaethIechydGwladol.validate("943 476 5919") # => nil
PublicProjects::CymruRhifYGwasanaethIechydGwladol.valid?("943 476 5919") # => true

# A malformed value fails with the rule it broke.
PublicProjects::CymruRhifYGwasanaethIechydGwladol.validate("§43 476 5919") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/cymru_rhif_y_gwasanaeth_iechyd_gwladol"

typed = "943 476 5919"
PublicProjects::CymruRhifYGwasanaethIechydGwladol.validate(typed) # => nil
PublicProjects::CymruRhifYGwasanaethIechydGwladol.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/cymru_rhif_y_gwasanaeth_iechyd_gwladol"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::CymruRhifYGwasanaethIechydGwladol.validate("§43 476 5919")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/cymru_rhif_y_gwasanaeth_iechyd_gwladol"

number = PublicProjects::CymruRhifYGwasanaethIechydGwladol::Identifier.parse("943 476 5919")
number.value # => "9434765919"
number.to_s # => "9434765919"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/cymru_rhif_y_gwasanaeth_iechyd_gwladol"

PublicProjects::CymruRhifYGwasanaethIechydGwladol.compact("943 476 5919") # => "9434765919"
```

### 5. Check many values at once

```ruby
require "publicprojects/cymru_rhif_y_gwasanaeth_iechyd_gwladol"

inputs = ["943 476 5919", "§43 476 5919", ""]
inputs.select { |value| PublicProjects::CymruRhifYGwasanaethIechydGwladol.valid?(value) } # => ["943 476 5919"]
inputs.count { |value| PublicProjects::CymruRhifYGwasanaethIechydGwladol.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/cymru_rhif_y_gwasanaeth_iechyd_gwladol"

error =
  begin
    PublicProjects::CymruRhifYGwasanaethIechydGwladol::Identifier.parse("§43 476 5919")
  rescue PublicProjects::CymruRhifYGwasanaethIechydGwladol::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::CymruRhifYGwasanaethIechydGwladol.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::CymruRhifYGwasanaethIechydGwladol::Identifier.try_parse("§43 476 5919") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `nil` |
| `9434765919` | `nil` |
| `943 476 5900` | `nil` |
| `999 999 9999` | `nil` |
| `943 476 5918` | `:checksum` |
| `943 476 5960` | `:checksum` |
| `943 476 591` | `:length` |
| `943 476 59190` | `:length` |
| `943 476 591X` | `:characters` |
| (empty string) | `:characters` |
| `9434765080` | `nil` |
| `9434765030` | `:checksum` |
| `9434765918` | `:checksum` |
| `§43 476 5919` | `:characters` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit (shared with England and the Isle of Man).

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `:length` | too few or too many characters once separators are removed | `943 476 591` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::CymruRhifYGwasanaethIechydGwladol.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::CymruRhifYGwasanaethIechydGwladol.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::CymruRhifYGwasanaethIechydGwladol.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::CymruRhifYGwasanaethIechydGwladol.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::CymruRhifYGwasanaethIechydGwladol::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::CymruRhifYGwasanaethIechydGwladol::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::CymruRhifYGwasanaethIechydGwladol::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `cymru-rhif-y-gwasanaeth-iechyd-gwladol` for every input.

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

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- [Specification](spec/index.md)
- Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol-input` and `cymru-rhif-y-gwasanaeth-iechyd-gwladol-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
