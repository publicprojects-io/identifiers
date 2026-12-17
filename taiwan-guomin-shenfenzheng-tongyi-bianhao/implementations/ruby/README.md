# taiwan-guomin-shenfenzheng-tongyi-bianhao-with-ruby

Validate the **National Identification Card Number** of **Taiwan** — 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/rust): same rules, same results.

## Introduction

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

**Where to find it:** Printed on the National Identification Card (國民身分證) and used for National Health Insurance, banking, tax filing and household registration.

| | |
|---|---|
| Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
| Identifier | National Identification Card Number |
| Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-taiwan-guomin-shenfenzheng-tongyi-bianhao
```

Or in a Gemfile:

```ruby
gem "publicprojects-taiwan-guomin-shenfenzheng-tongyi-bianhao"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/taiwan_guomin_shenfenzheng_tongyi_bianhao"`; everything lives in the module `PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/taiwan_guomin_shenfenzheng_tongyi_bianhao"

# A well-formed value passes.
PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.validate("A123456789") # => nil
PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.valid?("A123456789") # => true

# A malformed value fails with the rule it broke.
PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.validate("§123456789") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/taiwan_guomin_shenfenzheng_tongyi_bianhao"

typed = "A123456789"
PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.validate(typed) # => nil
PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/taiwan_guomin_shenfenzheng_tongyi_bianhao"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.validate("§123456789")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/taiwan_guomin_shenfenzheng_tongyi_bianhao"

number = PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao::Identifier.parse("A123456789")
number.value # => "A123456789"
number.to_s # => "A123456789"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/taiwan_guomin_shenfenzheng_tongyi_bianhao"

PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.compact("A123456789") # => "A123456789"
```

### 5. Check many values at once

```ruby
require "publicprojects/taiwan_guomin_shenfenzheng_tongyi_bianhao"

inputs = ["A123456789", "§123456789", ""]
inputs.select { |value| PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.valid?(value) } # => ["A123456789"]
inputs.count { |value| PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/taiwan_guomin_shenfenzheng_tongyi_bianhao"

error =
  begin
    PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao::Identifier.parse("§123456789")
  rescue PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao::Identifier.try_parse("§123456789") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456789` | `nil` |
| `A12345678` | `:length` |
| `0123456789` | `:structure` |
| `B123456789` | `:checksum` |
| `§123456789` | `:characters` |

## Format

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

## Validation rules

A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456789` |
| `:length` | too few or too many characters once separators are removed | `A12345678` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456789` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `B123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::TaiwanGuominShenfenzhengTongyiBianhao::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao` for every input.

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

- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
- [Specification](spec/index.md)
- Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
