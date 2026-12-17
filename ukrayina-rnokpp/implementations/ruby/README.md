# ukrayina-rnokpp-with-ruby

Validate the **Taxpayer Registration Card Number (RNOKPP)** of **Ukraine** — Реєстраційний номер облікової картки платника податків (РНОКПП) (Україна (Ukrayina)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`ukrayina-rnokpp`](https://github.com/publicprojects-io/ukrayina-rnokpp/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

**Where to find it:** Printed on the Taxpayer Registration Card (Картка платника податків) and required for employment, banking, and Ukraine's mandatory state social (including health) insurance records.

| | |
|---|---|
| Country | Ukraine (Україна (Ukrayina)), ISO 3166 code `UA` |
| Identifier | Taxpayer Registration Card Number (RNOKPP) |
| Native name | Реєстраційний номер облікової картки платника податків (РНОКПП) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-ukrayina-rnokpp
```

Or in a Gemfile:

```ruby
gem "publicprojects-ukrayina-rnokpp"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/ukrayina_rnokpp"`; everything lives in the module `PublicProjects::UkrayinaRnokpp`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/ukrayina_rnokpp"

# A well-formed value passes.
PublicProjects::UkrayinaRnokpp.validate("3006321856") # => nil
PublicProjects::UkrayinaRnokpp.valid?("3006321856") # => true

# A malformed value fails with the rule it broke.
PublicProjects::UkrayinaRnokpp.validate("§006321856") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/ukrayina_rnokpp"

typed = "3006321856"
PublicProjects::UkrayinaRnokpp.validate(typed) # => nil
PublicProjects::UkrayinaRnokpp.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/ukrayina_rnokpp"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::UkrayinaRnokpp.validate("§006321856")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/ukrayina_rnokpp"

number = PublicProjects::UkrayinaRnokpp::Identifier.parse("3006321856")
number.value # => "3006321856"
number.to_s # => "3006321856"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/ukrayina_rnokpp"

PublicProjects::UkrayinaRnokpp.compact("3006321856") # => "3006321856"
```

### 5. Check many values at once

```ruby
require "publicprojects/ukrayina_rnokpp"

inputs = ["3006321856", "§006321856", ""]
inputs.select { |value| PublicProjects::UkrayinaRnokpp.valid?(value) } # => ["3006321856"]
inputs.count { |value| PublicProjects::UkrayinaRnokpp.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/ukrayina_rnokpp"

error =
  begin
    PublicProjects::UkrayinaRnokpp::Identifier.parse("§006321856")
  rescue PublicProjects::UkrayinaRnokpp::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::UkrayinaRnokpp.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::UkrayinaRnokpp::Identifier.try_parse("§006321856") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3006321856` | `nil` |
| `300632185` | `:length` |
| `0006321856` | `:checksum` |
| `§006321856` | `:characters` |

## Format

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

## Validation rules

Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§006321856` |
| `:length` | too few or too many characters once separators are removed | `300632185` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0006321856` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::UkrayinaRnokpp.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::UkrayinaRnokpp.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::UkrayinaRnokpp.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::UkrayinaRnokpp.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::UkrayinaRnokpp::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::UkrayinaRnokpp::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::UkrayinaRnokpp::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `ukrayina-rnokpp` for every input.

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

- [Taxpayer Identification Number#Ukraine](https://en.wikipedia.org/wiki/Taxpayer_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-input` and `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
