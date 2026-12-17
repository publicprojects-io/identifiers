# qazaqstan-zheke-saikestendiru-nomiri-with-ruby

Validate the **Individual Identification Number (IIN)** of **Kazakhstan** — Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) (Қазақстан (Qazaqstan)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`qazaqstan-zheke-saikestendiru-nomiri`](https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

**Where to find it:** Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)), ISO 3166 code `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-qazaqstan-zheke-saikestendiru-nomiri
```

Or in a Gemfile:

```ruby
gem "publicprojects-qazaqstan-zheke-saikestendiru-nomiri"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"`; everything lives in the module `PublicProjects::QazaqstanZhekeSaikestendiruNomiri`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"

# A well-formed value passes.
PublicProjects::QazaqstanZhekeSaikestendiruNomiri.validate("950101300016") # => nil
PublicProjects::QazaqstanZhekeSaikestendiruNomiri.valid?("950101300016") # => true

# A malformed value fails with the rule it broke.
PublicProjects::QazaqstanZhekeSaikestendiruNomiri.validate("§50101300016") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"

typed = "950101300016"
PublicProjects::QazaqstanZhekeSaikestendiruNomiri.validate(typed) # => nil
PublicProjects::QazaqstanZhekeSaikestendiruNomiri.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::QazaqstanZhekeSaikestendiruNomiri.validate("§50101300016")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"

number = PublicProjects::QazaqstanZhekeSaikestendiruNomiri::Identifier.parse("950101300016")
number.value # => "950101300016"
number.to_s # => "950101300016"
"stored #{number.value.length} characters" # => "stored 12 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"

PublicProjects::QazaqstanZhekeSaikestendiruNomiri.compact("950101300016") # => "950101300016"
```

### 5. Check many values at once

```ruby
require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"

inputs = ["950101300016", "§50101300016", ""]
inputs.select { |value| PublicProjects::QazaqstanZhekeSaikestendiruNomiri.valid?(value) } # => ["950101300016"]
inputs.count { |value| PublicProjects::QazaqstanZhekeSaikestendiruNomiri.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"

error =
  begin
    PublicProjects::QazaqstanZhekeSaikestendiruNomiri::Identifier.parse("§50101300016")
  rescue PublicProjects::QazaqstanZhekeSaikestendiruNomiri::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::QazaqstanZhekeSaikestendiruNomiri.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::QazaqstanZhekeSaikestendiruNomiri::Identifier.try_parse("§50101300016") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `950101300016` | `nil` |
| `850101701234` | `:structure` |
| `851301501234` | `:date` |
| `8501015012` | `:length` |
| `050101300016` | `:checksum` |
| `§50101300016` | `:characters` |

## Format

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Validation rules

Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§50101300016` |
| `:length` | too few or too many characters once separators are removed | `8501015012` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `850101701234` |
| `:date` | the embedded date of birth is not a real calendar date | `851301501234` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `050101300016` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::QazaqstanZhekeSaikestendiruNomiri.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::QazaqstanZhekeSaikestendiruNomiri.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::QazaqstanZhekeSaikestendiruNomiri.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::QazaqstanZhekeSaikestendiruNomiri.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::QazaqstanZhekeSaikestendiruNomiri::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::QazaqstanZhekeSaikestendiruNomiri::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::QazaqstanZhekeSaikestendiruNomiri::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `qazaqstan-zheke-saikestendiru-nomiri` for every input.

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

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- [Specification](spec/index.md)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
