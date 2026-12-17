# malaysia-kad-pengenalan-with-ruby

Validate the **MyKad Number (NRIC)** of **Malaysia** — Nombor Kad Pengenalan (MyKad) (Malaysia) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`malaysia-kad-pengenalan`](https://github.com/publicprojects-io/malaysia-kad-pengenalan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

| | |
|---|---|
| Country | Malaysia, ISO 3166 code `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-malaysia-kad-pengenalan
```

Or in a Gemfile:

```ruby
gem "publicprojects-malaysia-kad-pengenalan"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/malaysia_kad_pengenalan"`; everything lives in the module `PublicProjects::MalaysiaKadPengenalan`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/malaysia_kad_pengenalan"

# A well-formed value passes.
PublicProjects::MalaysiaKadPengenalan.validate("800101-14-5678") # => nil
PublicProjects::MalaysiaKadPengenalan.valid?("800101-14-5678") # => true

# A malformed value fails with the rule it broke.
PublicProjects::MalaysiaKadPengenalan.validate("§00101-14-5678") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/malaysia_kad_pengenalan"

typed = "800101-14-5678"
PublicProjects::MalaysiaKadPengenalan.validate(typed) # => nil
PublicProjects::MalaysiaKadPengenalan.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/malaysia_kad_pengenalan"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::MalaysiaKadPengenalan.validate("§00101-14-5678")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/malaysia_kad_pengenalan"

number = PublicProjects::MalaysiaKadPengenalan::Identifier.parse("800101-14-5678")
number.value # => "800101145678"
number.to_s # => "800101145678"
"stored #{number.value.length} characters" # => "stored 12 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/malaysia_kad_pengenalan"

PublicProjects::MalaysiaKadPengenalan.compact("800101-14-5678") # => "800101145678"
```

### 5. Check many values at once

```ruby
require "publicprojects/malaysia_kad_pengenalan"

inputs = ["800101-14-5678", "§00101-14-5678", ""]
inputs.select { |value| PublicProjects::MalaysiaKadPengenalan.valid?(value) } # => ["800101-14-5678"]
inputs.count { |value| PublicProjects::MalaysiaKadPengenalan.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/malaysia_kad_pengenalan"

error =
  begin
    PublicProjects::MalaysiaKadPengenalan::Identifier.parse("§00101-14-5678")
  rescue PublicProjects::MalaysiaKadPengenalan::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::MalaysiaKadPengenalan.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::MalaysiaKadPengenalan::Identifier.try_parse("§00101-14-5678") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `800101-14-5678` | `nil` |
| `801301-14-5678` | `:date` |
| `800431-14-5678` | `:date` |
| `800101-14-567` | `:length` |
| `800101-14-567x` | `:characters` |
| `990229-14-5678` | `nil` |
| `800230-14-5678` | `:date` |
| `§00101-14-5678` | `:characters` |

## Format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Validation rules

Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101-14-567x` |
| `:length` | too few or too many characters once separators are removed | `800101-14-567` |
| `:date` | the embedded date of birth is not a real calendar date | `801301-14-5678` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::MalaysiaKadPengenalan.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::MalaysiaKadPengenalan.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::MalaysiaKadPengenalan.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::MalaysiaKadPengenalan.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::MalaysiaKadPengenalan::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::MalaysiaKadPengenalan::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::MalaysiaKadPengenalan::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `malaysia-kad-pengenalan` for every input.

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

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- [Specification](spec/index.md)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
