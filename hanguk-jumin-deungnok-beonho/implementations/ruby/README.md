# hanguk-jumin-deungnok-beonho-with-ruby

Validate the **Resident Registration Number (RRN)** of **South Korea** — 주민등록번호 (Jumin Deungnok Beonho) (한국 (Hanguk)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`hanguk-jumin-deungnok-beonho`](https://github.com/publicprojects-io/hanguk-jumin-deungnok-beonho/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

**Where to find it:** Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

| | |
|---|---|
| Country | South Korea (한국 (Hanguk)), ISO 3166 code `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-hanguk-jumin-deungnok-beonho
```

Or in a Gemfile:

```ruby
gem "publicprojects-hanguk-jumin-deungnok-beonho"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/hanguk_jumin_deungnok_beonho"`; everything lives in the module `PublicProjects::HangukJuminDeungnokBeonho`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/hanguk_jumin_deungnok_beonho"

# A well-formed value passes.
PublicProjects::HangukJuminDeungnokBeonho.validate("800101-1234567") # => nil
PublicProjects::HangukJuminDeungnokBeonho.valid?("800101-1234567") # => true

# A malformed value fails with the rule it broke.
PublicProjects::HangukJuminDeungnokBeonho.validate("§00101-1234567") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/hanguk_jumin_deungnok_beonho"

typed = "800101-1234567"
PublicProjects::HangukJuminDeungnokBeonho.validate(typed) # => nil
PublicProjects::HangukJuminDeungnokBeonho.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/hanguk_jumin_deungnok_beonho"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::HangukJuminDeungnokBeonho.validate("§00101-1234567")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/hanguk_jumin_deungnok_beonho"

number = PublicProjects::HangukJuminDeungnokBeonho::Identifier.parse("800101-1234567")
number.value # => "8001011234567"
number.to_s # => "8001011234567"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/hanguk_jumin_deungnok_beonho"

PublicProjects::HangukJuminDeungnokBeonho.compact("800101-1234567") # => "8001011234567"
```

### 5. Check many values at once

```ruby
require "publicprojects/hanguk_jumin_deungnok_beonho"

inputs = ["800101-1234567", "§00101-1234567", ""]
inputs.select { |value| PublicProjects::HangukJuminDeungnokBeonho.valid?(value) } # => ["800101-1234567"]
inputs.count { |value| PublicProjects::HangukJuminDeungnokBeonho.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/hanguk_jumin_deungnok_beonho"

error =
  begin
    PublicProjects::HangukJuminDeungnokBeonho::Identifier.parse("§00101-1234567")
  rescue PublicProjects::HangukJuminDeungnokBeonho::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::HangukJuminDeungnokBeonho.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::HangukJuminDeungnokBeonho::Identifier.try_parse("§00101-1234567") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `800101-1234567` | `nil` |
| `000229-3000000` | `nil` |
| `000229-1000000` | `:date` |
| `800101123456` | `:length` |
| `§00101-1234567` | `:characters` |

## Format

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check digit, so the old check is not applied: only the date.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§00101-1234567` |
| `:length` | too few or too many characters once separators are removed | `800101123456` |
| `:date` | the embedded date of birth is not a real calendar date | `000229-1000000` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::HangukJuminDeungnokBeonho.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::HangukJuminDeungnokBeonho.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::HangukJuminDeungnokBeonho.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::HangukJuminDeungnokBeonho.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::HangukJuminDeungnokBeonho::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::HangukJuminDeungnokBeonho::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::HangukJuminDeungnokBeonho::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `hanguk-jumin-deungnok-beonho` for every input.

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

- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
- [Specification](spec/index.md)
- Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
