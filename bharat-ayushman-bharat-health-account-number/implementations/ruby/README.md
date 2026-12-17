# bharat-ayushman-bharat-health-account-number-with-ruby

Validate the **Ayushman Bharat Health Account (ABHA) Number** of **India** — आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) (भारत (Bhārat)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`bharat-ayushman-bharat-health-account-number`](https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

**Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-bharat-ayushman-bharat-health-account-number
```

Or in a Gemfile:

```ruby
gem "publicprojects-bharat-ayushman-bharat-health-account-number"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/bharat_ayushman_bharat_health_account_number"`; everything lives in the module `PublicProjects::BharatAyushmanBharatHealthAccountNumber`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/bharat_ayushman_bharat_health_account_number"

# A well-formed value passes.
PublicProjects::BharatAyushmanBharatHealthAccountNumber.validate("12-3456-7890-1234") # => nil
PublicProjects::BharatAyushmanBharatHealthAccountNumber.valid?("12-3456-7890-1234") # => true

# A malformed value fails with the rule it broke.
PublicProjects::BharatAyushmanBharatHealthAccountNumber.validate("§2-3456-7890-1234") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/bharat_ayushman_bharat_health_account_number"

typed = "12-3456-7890-1234"
PublicProjects::BharatAyushmanBharatHealthAccountNumber.validate(typed) # => nil
PublicProjects::BharatAyushmanBharatHealthAccountNumber.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/bharat_ayushman_bharat_health_account_number"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::BharatAyushmanBharatHealthAccountNumber.validate("§2-3456-7890-1234")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/bharat_ayushman_bharat_health_account_number"

number = PublicProjects::BharatAyushmanBharatHealthAccountNumber::Identifier.parse("12-3456-7890-1234")
number.value # => "12345678901234"
number.to_s # => "12345678901234"
"stored #{number.value.length} characters" # => "stored 14 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/bharat_ayushman_bharat_health_account_number"

PublicProjects::BharatAyushmanBharatHealthAccountNumber.compact("12-3456-7890-1234") # => "12345678901234"
```

### 5. Check many values at once

```ruby
require "publicprojects/bharat_ayushman_bharat_health_account_number"

inputs = ["12-3456-7890-1234", "§2-3456-7890-1234", ""]
inputs.select { |value| PublicProjects::BharatAyushmanBharatHealthAccountNumber.valid?(value) } # => ["12-3456-7890-1234"]
inputs.count { |value| PublicProjects::BharatAyushmanBharatHealthAccountNumber.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/bharat_ayushman_bharat_health_account_number"

error =
  begin
    PublicProjects::BharatAyushmanBharatHealthAccountNumber::Identifier.parse("§2-3456-7890-1234")
  rescue PublicProjects::BharatAyushmanBharatHealthAccountNumber::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::BharatAyushmanBharatHealthAccountNumber.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::BharatAyushmanBharatHealthAccountNumber::Identifier.try_parse("§2-3456-7890-1234") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `nil` |
| `1234567890123` | `:length` |
| `§2-3456-7890-1234` | `:characters` |

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Validation rules

Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2-3456-7890-1234` |
| `:length` | too few or too many characters once separators are removed | `1234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::BharatAyushmanBharatHealthAccountNumber.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::BharatAyushmanBharatHealthAccountNumber.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::BharatAyushmanBharatHealthAccountNumber.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::BharatAyushmanBharatHealthAccountNumber.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::BharatAyushmanBharatHealthAccountNumber::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::BharatAyushmanBharatHealthAccountNumber::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::BharatAyushmanBharatHealthAccountNumber::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `bharat-ayushman-bharat-health-account-number` for every input.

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

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- [Specification](spec/index.md)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
