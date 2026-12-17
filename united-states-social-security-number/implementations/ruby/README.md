# united-states-social-security-number-with-ruby

Validate the **Social Security Number (SSN)** of **United States** in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-united-states-social-security-number
```

Or in a Gemfile:

```ruby
gem "publicprojects-united-states-social-security-number"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/united_states_social_security_number"`; everything lives in the module `PublicProjects::UnitedStatesSocialSecurityNumber`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/united_states_social_security_number"

# A well-formed value passes.
PublicProjects::UnitedStatesSocialSecurityNumber.validate("123-45-6789") # => nil
PublicProjects::UnitedStatesSocialSecurityNumber.valid?("123-45-6789") # => true

# A malformed value fails with the rule it broke.
PublicProjects::UnitedStatesSocialSecurityNumber.validate("§23-45-6789") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/united_states_social_security_number"

typed = "123-45-6789"
PublicProjects::UnitedStatesSocialSecurityNumber.validate(typed) # => nil
PublicProjects::UnitedStatesSocialSecurityNumber.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/united_states_social_security_number"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::UnitedStatesSocialSecurityNumber.validate("§23-45-6789")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/united_states_social_security_number"

number = PublicProjects::UnitedStatesSocialSecurityNumber::Identifier.parse("123-45-6789")
number.value # => "123456789"
number.to_s # => "123456789"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/united_states_social_security_number"

PublicProjects::UnitedStatesSocialSecurityNumber.compact("123-45-6789") # => "123456789"
```

### 5. Check many values at once

```ruby
require "publicprojects/united_states_social_security_number"

inputs = ["123-45-6789", "§23-45-6789", ""]
inputs.select { |value| PublicProjects::UnitedStatesSocialSecurityNumber.valid?(value) } # => ["123-45-6789"]
inputs.count { |value| PublicProjects::UnitedStatesSocialSecurityNumber.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/united_states_social_security_number"

error =
  begin
    PublicProjects::UnitedStatesSocialSecurityNumber::Identifier.parse("§23-45-6789")
  rescue PublicProjects::UnitedStatesSocialSecurityNumber::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::UnitedStatesSocialSecurityNumber.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::UnitedStatesSocialSecurityNumber::Identifier.try_parse("§23-45-6789") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-45-6789` | `nil` |
| `899-99-9999` | `nil` |
| `000-12-3456` | `:structure` |
| `666-12-3456` | `:structure` |
| `900-12-3456` | `:structure` |
| `123-00-6789` | `:structure` |
| `123-45-0000` | `:structure` |
| `123-45-678` | `:length` |
| `123-45-678x` | `:characters` |
| `000-45-6789` | `:structure` |
| `666-45-6789` | `:structure` |
| `900-45-6789` | `:structure` |
| `§23-45-6789` | `:characters` |

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `:length` | too few or too many characters once separators are removed | `123-45-678` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::UnitedStatesSocialSecurityNumber.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::UnitedStatesSocialSecurityNumber.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::UnitedStatesSocialSecurityNumber.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::UnitedStatesSocialSecurityNumber.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::UnitedStatesSocialSecurityNumber::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::UnitedStatesSocialSecurityNumber::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::UnitedStatesSocialSecurityNumber::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `united-states-social-security-number` for every input.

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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
