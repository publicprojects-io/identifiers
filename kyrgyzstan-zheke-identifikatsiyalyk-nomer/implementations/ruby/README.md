# kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-ruby

Validate the **Personal Identification Number (PIN)** of **Kyrgyzstan** — Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) (Кыргызстан (Kyrgyzstan)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`kyrgyzstan-zheke-identifikatsiyalyk-nomer`](https://github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

**Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth certificates; used as the tax number on tax and social-insurance documents.

| | |
|---|---|
| Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
| Identifier | Personal Identification Number (PIN) |
| Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-kyrgyzstan-zheke-identifikatsiyalyk-nomer
```

Or in a Gemfile:

```ruby
gem "publicprojects-kyrgyzstan-zheke-identifikatsiyalyk-nomer"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/kyrgyzstan_zheke_identifikatsiyalyk_nomer"`; everything lives in the module `PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/kyrgyzstan_zheke_identifikatsiyalyk_nomer"

# A well-formed value passes.
PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("21501199010012") # => nil
PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.valid?("21501199010012") # => true

# A malformed value fails with the rule it broke.
PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("§1501199010012") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/kyrgyzstan_zheke_identifikatsiyalyk_nomer"

typed = "21501199010012"
PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(typed) # => nil
PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/kyrgyzstan_zheke_identifikatsiyalyk_nomer"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("§1501199010012")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/kyrgyzstan_zheke_identifikatsiyalyk_nomer"

number = PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer::Identifier.parse("21501199010012")
number.value # => "21501199010012"
number.to_s # => "21501199010012"
"stored #{number.value.length} characters" # => "stored 14 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/kyrgyzstan_zheke_identifikatsiyalyk_nomer"

PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.compact("21501199010012") # => "21501199010012"
```

### 5. Check many values at once

```ruby
require "publicprojects/kyrgyzstan_zheke_identifikatsiyalyk_nomer"

inputs = ["21501199010012", "§1501199010012", ""]
inputs.select { |value| PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.valid?(value) } # => ["21501199010012"]
inputs.count { |value| PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/kyrgyzstan_zheke_identifikatsiyalyk_nomer"

error =
  begin
    PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer::Identifier.parse("§1501199010012")
  rescue PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer::Identifier.try_parse("§1501199010012") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `21501199010012` | `nil` |
| `2150119901001` | `:length` |
| `01501199010012` | `:structure` |
| `23002199010012` | `:date` |
| `12902200050011` | `nil` |
| `§1501199010012` | `:characters` |

## Format

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

## Validation rules

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN); a legal entity's begins with 0.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1501199010012` |
| `:length` | too few or too many characters once separators are removed | `2150119901001` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01501199010012` |
| `:date` | the embedded date of birth is not a real calendar date | `23002199010012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::KyrgyzstanZhekeIdentifikatsiyalykNomer::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `kyrgyzstan-zheke-identifikatsiyalyk-nomer` for every input.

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
- Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer-input` and `kyrgyzstan-zheke-identifikatsiyalyk-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
