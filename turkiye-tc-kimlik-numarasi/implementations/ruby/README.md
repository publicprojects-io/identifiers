# turkiye-tc-kimlik-numarasi-with-ruby

Validate the **Turkish Republic Identity Number** of **Turkey** — T.C. Kimlik Numarası (Türkiye) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`turkiye-tc-kimlik-numarasi`](https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

| | |
|---|---|
| Country | Turkey (Türkiye), ISO 3166 code `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-turkiye-tc-kimlik-numarasi
```

Or in a Gemfile:

```ruby
gem "publicprojects-turkiye-tc-kimlik-numarasi"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/turkiye_tc_kimlik_numarasi"`; everything lives in the module `PublicProjects::TurkiyeTcKimlikNumarasi`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/turkiye_tc_kimlik_numarasi"

# A well-formed value passes.
PublicProjects::TurkiyeTcKimlikNumarasi.validate("10000000146") # => nil
PublicProjects::TurkiyeTcKimlikNumarasi.valid?("10000000146") # => true

# A malformed value fails with the rule it broke.
PublicProjects::TurkiyeTcKimlikNumarasi.validate("§0000000146") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/turkiye_tc_kimlik_numarasi"

typed = "10000000146"
PublicProjects::TurkiyeTcKimlikNumarasi.validate(typed) # => nil
PublicProjects::TurkiyeTcKimlikNumarasi.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/turkiye_tc_kimlik_numarasi"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::TurkiyeTcKimlikNumarasi.validate("§0000000146")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/turkiye_tc_kimlik_numarasi"

number = PublicProjects::TurkiyeTcKimlikNumarasi::Identifier.parse("10000000146")
number.value # => "10000000146"
number.to_s # => "10000000146"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/turkiye_tc_kimlik_numarasi"

PublicProjects::TurkiyeTcKimlikNumarasi.compact("10000000146") # => "10000000146"
```

### 5. Check many values at once

```ruby
require "publicprojects/turkiye_tc_kimlik_numarasi"

inputs = ["10000000146", "§0000000146", ""]
inputs.select { |value| PublicProjects::TurkiyeTcKimlikNumarasi.valid?(value) } # => ["10000000146"]
inputs.count { |value| PublicProjects::TurkiyeTcKimlikNumarasi.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/turkiye_tc_kimlik_numarasi"

error =
  begin
    PublicProjects::TurkiyeTcKimlikNumarasi::Identifier.parse("§0000000146")
  rescue PublicProjects::TurkiyeTcKimlikNumarasi::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::TurkiyeTcKimlikNumarasi.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::TurkiyeTcKimlikNumarasi::Identifier.try_parse("§0000000146") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10000000146` | `nil` |
| `1234567890` | `:length` |
| `1234567890x` | `:characters` |
| `00000000146` | `:structure` |
| `20000000146` | `:checksum` |
| `§0000000146` | `:characters` |

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Validation rules

Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `1234567890x` |
| `:length` | too few or too many characters once separators are removed | `1234567890` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00000000146` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `20000000146` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::TurkiyeTcKimlikNumarasi.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::TurkiyeTcKimlikNumarasi.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::TurkiyeTcKimlikNumarasi.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::TurkiyeTcKimlikNumarasi.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::TurkiyeTcKimlikNumarasi::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::TurkiyeTcKimlikNumarasi::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::TurkiyeTcKimlikNumarasi::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `turkiye-tc-kimlik-numarasi` for every input.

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

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
