# yisrael-teudat-zehut-with-ruby

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`yisrael-teudat-zehut`](https://github.com/publicprojects-io/yisrael-teudat-zehut/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-yisrael-teudat-zehut
```

Or in a Gemfile:

```ruby
gem "publicprojects-yisrael-teudat-zehut"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/yisrael_teudat_zehut"`; everything lives in the module `PublicProjects::YisraelTeudatZehut`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/yisrael_teudat_zehut"

# A well-formed value passes.
PublicProjects::YisraelTeudatZehut.validate("000000018") # => nil
PublicProjects::YisraelTeudatZehut.valid?("000000018") # => true

# A malformed value fails with the rule it broke.
PublicProjects::YisraelTeudatZehut.validate("§00000018") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/yisrael_teudat_zehut"

typed = "000000018"
PublicProjects::YisraelTeudatZehut.validate(typed) # => nil
PublicProjects::YisraelTeudatZehut.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/yisrael_teudat_zehut"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::YisraelTeudatZehut.validate("§00000018")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/yisrael_teudat_zehut"

number = PublicProjects::YisraelTeudatZehut::Identifier.parse("000000018")
number.value # => "000000018"
number.to_s # => "000000018"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/yisrael_teudat_zehut"

PublicProjects::YisraelTeudatZehut.compact("000000018") # => "000000018"
```

### 5. Check many values at once

```ruby
require "publicprojects/yisrael_teudat_zehut"

inputs = ["000000018", "§00000018", ""]
inputs.select { |value| PublicProjects::YisraelTeudatZehut.valid?(value) } # => ["000000018"]
inputs.count { |value| PublicProjects::YisraelTeudatZehut.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/yisrael_teudat_zehut"

error =
  begin
    PublicProjects::YisraelTeudatZehut::Identifier.parse("§00000018")
  rescue PublicProjects::YisraelTeudatZehut::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::YisraelTeudatZehut.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::YisraelTeudatZehut::Identifier.try_parse("§00000018") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `000000018` | `nil` |
| `123456782` | `nil` |
| `123456783` | `:checksum` |
| `18` | `:length` |
| `12345678x` | `:characters` |
| `000000019` | `:checksum` |
| `§00000018` | `:characters` |

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Validation rules

Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `:length` | too few or too many characters once separators are removed | `18` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::YisraelTeudatZehut.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::YisraelTeudatZehut.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::YisraelTeudatZehut.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::YisraelTeudatZehut.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::YisraelTeudatZehut::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::YisraelTeudatZehut::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::YisraelTeudatZehut::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `yisrael-teudat-zehut` for every input.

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

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- [Specification](spec/index.md)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
