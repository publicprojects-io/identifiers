# magyarorszag-taj-szam-with-ruby

Validate the **Social Security Identification Sign (TAJ)** of **Hungary** — Társadalombiztosítási Azonosító Jel (TAJ) (Magyarország) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`magyarorszag-taj-szam`](https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

**Where to find it:** Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

| | |
|---|---|
| Country | Hungary (Magyarország), ISO 3166 code `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-magyarorszag-taj-szam
```

Or in a Gemfile:

```ruby
gem "publicprojects-magyarorszag-taj-szam"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/magyarorszag_taj_szam"`; everything lives in the module `PublicProjects::MagyarorszagTajSzam`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/magyarorszag_taj_szam"

# A well-formed value passes.
PublicProjects::MagyarorszagTajSzam.validate("111 111 110") # => nil
PublicProjects::MagyarorszagTajSzam.valid?("111 111 110") # => true

# A malformed value fails with the rule it broke.
PublicProjects::MagyarorszagTajSzam.validate("§11 111 110") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/magyarorszag_taj_szam"

typed = "111 111 110"
PublicProjects::MagyarorszagTajSzam.validate(typed) # => nil
PublicProjects::MagyarorszagTajSzam.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/magyarorszag_taj_szam"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::MagyarorszagTajSzam.validate("§11 111 110")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/magyarorszag_taj_szam"

number = PublicProjects::MagyarorszagTajSzam::Identifier.parse("111 111 110")
number.value # => "111111110"
number.to_s # => "111111110"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/magyarorszag_taj_szam"

PublicProjects::MagyarorszagTajSzam.compact("111 111 110") # => "111111110"
```

### 5. Check many values at once

```ruby
require "publicprojects/magyarorszag_taj_szam"

inputs = ["111 111 110", "§11 111 110", ""]
inputs.select { |value| PublicProjects::MagyarorszagTajSzam.valid?(value) } # => ["111 111 110"]
inputs.count { |value| PublicProjects::MagyarorszagTajSzam.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/magyarorszag_taj_szam"

error =
  begin
    PublicProjects::MagyarorszagTajSzam::Identifier.parse("§11 111 110")
  rescue PublicProjects::MagyarorszagTajSzam::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::MagyarorszagTajSzam.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::MagyarorszagTajSzam::Identifier.try_parse("§11 111 110") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111 111 110` | `nil` |
| `123 456 788` | `nil` |
| `123 456 789` | `:checksum` |
| `123 456 78` | `:length` |
| `123 456 78x` | `:characters` |
| `111 111 111` | `:checksum` |
| `§11 111 110` | `:characters` |

## Format

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Validation rules

Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `:length` | too few or too many characters once separators are removed | `123 456 78` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::MagyarorszagTajSzam.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::MagyarorszagTajSzam.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::MagyarorszagTajSzam.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::MagyarorszagTajSzam.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::MagyarorszagTajSzam::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::MagyarorszagTajSzam::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::MagyarorszagTajSzam::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `magyarorszag-taj-szam` for every input.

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

- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)
- [Specification](spec/index.md)
- Lily Design System `magyarorszag-taj-szam-input` and `magyarorszag-taj-szam-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
