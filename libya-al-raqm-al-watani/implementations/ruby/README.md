# libya-al-raqm-al-watani-with-ruby

Validate the **National Number** of **Libya** — الرقم الوطني (al-Raqm al-Waṭanī) (ليبيا (Lībiyā)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`libya-al-raqm-al-watani`](https://github.com/publicprojects-io/libya-al-raqm-al-watani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

**Where to find it:** Printed on the family book, birth certificate and passport, and asked for by salary, banking and civil registry services.

| | |
|---|---|
| Country | Libya (ليبيا (Lībiyā)), ISO 3166 code `LY` |
| Identifier | National Number |
| Native name | الرقم الوطني (al-Raqm al-Waṭanī) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-libya-al-raqm-al-watani
```

Or in a Gemfile:

```ruby
gem "publicprojects-libya-al-raqm-al-watani"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/libya_al_raqm_al_watani"`; everything lives in the module `PublicProjects::LibyaAlRaqmAlWatani`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/libya_al_raqm_al_watani"

# A well-formed value passes.
PublicProjects::LibyaAlRaqmAlWatani.validate("119800012345") # => nil
PublicProjects::LibyaAlRaqmAlWatani.valid?("119800012345") # => true

# A malformed value fails with the rule it broke.
PublicProjects::LibyaAlRaqmAlWatani.validate("§19800012345") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/libya_al_raqm_al_watani"

typed = "119800012345"
PublicProjects::LibyaAlRaqmAlWatani.validate(typed) # => nil
PublicProjects::LibyaAlRaqmAlWatani.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/libya_al_raqm_al_watani"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::LibyaAlRaqmAlWatani.validate("§19800012345")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/libya_al_raqm_al_watani"

number = PublicProjects::LibyaAlRaqmAlWatani::Identifier.parse("119800012345")
number.value # => "119800012345"
number.to_s # => "119800012345"
"stored #{number.value.length} characters" # => "stored 12 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/libya_al_raqm_al_watani"

PublicProjects::LibyaAlRaqmAlWatani.compact("119800012345") # => "119800012345"
```

### 5. Check many values at once

```ruby
require "publicprojects/libya_al_raqm_al_watani"

inputs = ["119800012345", "§19800012345", ""]
inputs.select { |value| PublicProjects::LibyaAlRaqmAlWatani.valid?(value) } # => ["119800012345"]
inputs.count { |value| PublicProjects::LibyaAlRaqmAlWatani.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/libya_al_raqm_al_watani"

error =
  begin
    PublicProjects::LibyaAlRaqmAlWatani::Identifier.parse("§19800012345")
  rescue PublicProjects::LibyaAlRaqmAlWatani::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::LibyaAlRaqmAlWatani.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::LibyaAlRaqmAlWatani::Identifier.try_parse("§19800012345") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `119800012345` | `nil` |
| `11980001234` | `:length` |
| `319800012345` | `:structure` |
| `118800012345` | `:structure` |
| `220050012345` | `nil` |
| `§19800012345` | `:characters` |

## Format

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

## Validation rules

Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§19800012345` |
| `:length` | too few or too many characters once separators are removed | `11980001234` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `319800012345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::LibyaAlRaqmAlWatani.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::LibyaAlRaqmAlWatani.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::LibyaAlRaqmAlWatani.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::LibyaAlRaqmAlWatani.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::LibyaAlRaqmAlWatani::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::LibyaAlRaqmAlWatani::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::LibyaAlRaqmAlWatani::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `libya-al-raqm-al-watani` for every input.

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
- Lily Design System `libya-al-raqm-al-watani-input` and `libya-al-raqm-al-watani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
