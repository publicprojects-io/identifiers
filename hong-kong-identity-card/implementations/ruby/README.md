# hong-kong-identity-card-with-ruby

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-hong-kong-identity-card
```

Or in a Gemfile:

```ruby
gem "publicprojects-hong-kong-identity-card"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/hong_kong_identity_card"`; everything lives in the module `PublicProjects::HongKongIdentityCard`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/hong_kong_identity_card"

# A well-formed value passes.
PublicProjects::HongKongIdentityCard.validate("A123456(3)") # => nil
PublicProjects::HongKongIdentityCard.valid?("A123456(3)") # => true

# A malformed value fails with the rule it broke.
PublicProjects::HongKongIdentityCard.validate("§123456(3)") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/hong_kong_identity_card"

typed = "A123456(3)"
PublicProjects::HongKongIdentityCard.validate(typed) # => nil
PublicProjects::HongKongIdentityCard.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/hong_kong_identity_card"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::HongKongIdentityCard.validate("§123456(3)")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/hong_kong_identity_card"

number = PublicProjects::HongKongIdentityCard::Identifier.parse("A123456(3)")
number.value # => "A1234563"
number.to_s # => "A1234563"
"stored #{number.value.length} characters" # => "stored 8 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/hong_kong_identity_card"

PublicProjects::HongKongIdentityCard.compact("A123456(3)") # => "A1234563"
```

### 5. Check many values at once

```ruby
require "publicprojects/hong_kong_identity_card"

inputs = ["A123456(3)", "§123456(3)", ""]
inputs.select { |value| PublicProjects::HongKongIdentityCard.valid?(value) } # => ["A123456(3)"]
inputs.count { |value| PublicProjects::HongKongIdentityCard.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/hong_kong_identity_card"

error =
  begin
    PublicProjects::HongKongIdentityCard::Identifier.parse("§123456(3)")
  rescue PublicProjects::HongKongIdentityCard::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::HongKongIdentityCard.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::HongKongIdentityCard::Identifier.try_parse("§123456(3)") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456(3)` | `nil` |
| `A1234563` | `nil` |
| `A123456(4)` | `:checksum` |
| `123456AB(3)` | `:structure` |
| `A12345(3)` | `:length` |
| `a123456(3)` | `:characters` |
| `AB123402(A)` | `nil` |
| `A123404(0)` | `nil` |
| `ABC12345(6)` | `:structure` |
| `A123456(B)` | `:structure` |
| `§123456(3)` | `:characters` |

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Validation rules

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `a123456(3)` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `123456AB(3)` |
| `:length` | too few or too many characters once separators are removed | `A12345(3)` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456(4)` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::HongKongIdentityCard.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::HongKongIdentityCard.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::HongKongIdentityCard.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::HongKongIdentityCard.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::HongKongIdentityCard::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::HongKongIdentityCard::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::HongKongIdentityCard::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `hong-kong-identity-card` for every input.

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

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- [Specification](spec/index.md)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
