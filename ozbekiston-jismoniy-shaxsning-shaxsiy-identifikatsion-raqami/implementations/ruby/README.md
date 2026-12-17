# ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-ruby

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
```

Or in a Gemfile:

```ruby
gem "publicprojects-ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami"`; everything lives in the module `PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami"

# A well-formed value passes.
PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("31234567890123") # => nil
PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.valid?("31234567890123") # => true

# A malformed value fails with the rule it broke.
PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("§1234567890123") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami"

typed = "31234567890123"
PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(typed) # => nil
PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("§1234567890123")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami"

number = PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::Identifier.parse("31234567890123")
number.value # => "31234567890123"
number.to_s # => "31234567890123"
"stored #{number.value.length} characters" # => "stored 14 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami"

PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact("31234567890123") # => "31234567890123"
```

### 5. Check many values at once

```ruby
require "publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami"

inputs = ["31234567890123", "§1234567890123", ""]
inputs.select { |value| PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.valid?(value) } # => ["31234567890123"]
inputs.count { |value| PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami"

error =
  begin
    PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::Identifier.parse("§1234567890123")
  rescue PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::Identifier.try_parse("§1234567890123") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `31234567890123` | `nil` |
| `3123456789012` | `:length` |
| `01234567890123` | `:structure` |
| `§1234567890123` | `:characters` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `:length` | too few or too many characters once separators are removed | `3123456789012` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` for every input.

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

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
