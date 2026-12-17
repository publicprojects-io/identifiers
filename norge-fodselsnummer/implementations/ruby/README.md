# norge-fodselsnummer-with-ruby

Validate the **Birth Number / 11-digit Personal ID** of **Norway** — Fødselsnummer (Norge) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`norge-fodselsnummer`](https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

**Where to find it:** Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

| | |
|---|---|
| Country | Norway (Norge), ISO 3166 code `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-norge-fodselsnummer
```

Or in a Gemfile:

```ruby
gem "publicprojects-norge-fodselsnummer"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/norge_fodselsnummer"`; everything lives in the module `PublicProjects::NorgeFodselsnummer`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/norge_fodselsnummer"

# A well-formed value passes.
PublicProjects::NorgeFodselsnummer.validate("01010750160") # => nil
PublicProjects::NorgeFodselsnummer.valid?("01010750160") # => true

# A malformed value fails with the rule it broke.
PublicProjects::NorgeFodselsnummer.validate("§1010750160") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/norge_fodselsnummer"

typed = "01010750160"
PublicProjects::NorgeFodselsnummer.validate(typed) # => nil
PublicProjects::NorgeFodselsnummer.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/norge_fodselsnummer"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::NorgeFodselsnummer.validate("§1010750160")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/norge_fodselsnummer"

number = PublicProjects::NorgeFodselsnummer::Identifier.parse("01010750160")
number.value # => "01010750160"
number.to_s # => "01010750160"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/norge_fodselsnummer"

PublicProjects::NorgeFodselsnummer.compact("01010750160") # => "01010750160"
```

### 5. Check many values at once

```ruby
require "publicprojects/norge_fodselsnummer"

inputs = ["01010750160", "§1010750160", ""]
inputs.select { |value| PublicProjects::NorgeFodselsnummer.valid?(value) } # => ["01010750160"]
inputs.count { |value| PublicProjects::NorgeFodselsnummer.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/norge_fodselsnummer"

error =
  begin
    PublicProjects::NorgeFodselsnummer::Identifier.parse("§1010750160")
  rescue PublicProjects::NorgeFodselsnummer::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::NorgeFodselsnummer.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::NorgeFodselsnummer::Identifier.try_parse("§1010750160") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01010750160` | `nil` |
| `0101851000` | `:length` |
| `0101851000x` | `:characters` |
| `81010750160` | `:date` |
| `11010750160` | `:checksum` |
| `§1010750160` | `:characters` |

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Validation rules

Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `0101851000x` |
| `:length` | too few or too many characters once separators are removed | `0101851000` |
| `:date` | the embedded date of birth is not a real calendar date | `81010750160` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `11010750160` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::NorgeFodselsnummer.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::NorgeFodselsnummer.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::NorgeFodselsnummer.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::NorgeFodselsnummer.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::NorgeFodselsnummer::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::NorgeFodselsnummer::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::NorgeFodselsnummer::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `norge-fodselsnummer` for every input.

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

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- [Specification](spec/index.md)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
