# qatar-al-raqm-al-shakhsi-with-ruby

Validate the **Qatar ID Number (QID)** of **Qatar** — الرقم الشخصي (al-Raqm al-Shakhṣī) (قطر (Qaṭar)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`qatar-al-raqm-al-shakhsi`](https://github.com/publicprojects-io/qatar-al-raqm-al-shakhsi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

**Where to find it:** Printed on the Qatar ID card for citizens and residents, and shown in the Metrash app.

| | |
|---|---|
| Country | Qatar (قطر (Qaṭar)), ISO 3166 code `QA` |
| Identifier | Qatar ID Number (QID) |
| Native name | الرقم الشخصي (al-Raqm al-Shakhṣī) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-qatar-al-raqm-al-shakhsi
```

Or in a Gemfile:

```ruby
gem "publicprojects-qatar-al-raqm-al-shakhsi"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/qatar_al_raqm_al_shakhsi"`; everything lives in the module `PublicProjects::QatarAlRaqmAlShakhsi`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/qatar_al_raqm_al_shakhsi"

# A well-formed value passes.
PublicProjects::QatarAlRaqmAlShakhsi.validate("28563412345") # => nil
PublicProjects::QatarAlRaqmAlShakhsi.valid?("28563412345") # => true

# A malformed value fails with the rule it broke.
PublicProjects::QatarAlRaqmAlShakhsi.validate("§8563412345") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/qatar_al_raqm_al_shakhsi"

typed = "28563412345"
PublicProjects::QatarAlRaqmAlShakhsi.validate(typed) # => nil
PublicProjects::QatarAlRaqmAlShakhsi.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/qatar_al_raqm_al_shakhsi"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::QatarAlRaqmAlShakhsi.validate("§8563412345")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/qatar_al_raqm_al_shakhsi"

number = PublicProjects::QatarAlRaqmAlShakhsi::Identifier.parse("28563412345")
number.value # => "28563412345"
number.to_s # => "28563412345"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/qatar_al_raqm_al_shakhsi"

PublicProjects::QatarAlRaqmAlShakhsi.compact("28563412345") # => "28563412345"
```

### 5. Check many values at once

```ruby
require "publicprojects/qatar_al_raqm_al_shakhsi"

inputs = ["28563412345", "§8563412345", ""]
inputs.select { |value| PublicProjects::QatarAlRaqmAlShakhsi.valid?(value) } # => ["28563412345"]
inputs.count { |value| PublicProjects::QatarAlRaqmAlShakhsi.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/qatar_al_raqm_al_shakhsi"

error =
  begin
    PublicProjects::QatarAlRaqmAlShakhsi::Identifier.parse("§8563412345")
  rescue PublicProjects::QatarAlRaqmAlShakhsi::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::QatarAlRaqmAlShakhsi.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::QatarAlRaqmAlShakhsi::Identifier.try_parse("§8563412345") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `28563412345` | `nil` |
| `2856341234` | `:length` |
| `18563412345` | `:structure` |
| `§8563412345` | `:characters` |

## Format

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

## Validation rules

Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§8563412345` |
| `:length` | too few or too many characters once separators are removed | `2856341234` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `18563412345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::QatarAlRaqmAlShakhsi.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::QatarAlRaqmAlShakhsi.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::QatarAlRaqmAlShakhsi.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::QatarAlRaqmAlShakhsi.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::QatarAlRaqmAlShakhsi::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::QatarAlRaqmAlShakhsi::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::QatarAlRaqmAlShakhsi::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `qatar-al-raqm-al-shakhsi` for every input.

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
- Lily Design System `qatar-al-raqm-al-shakhsi-input` and `qatar-al-raqm-al-shakhsi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
