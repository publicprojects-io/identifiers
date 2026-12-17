# al-kuwayt-al-raqm-al-madani-with-ruby

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`al-kuwayt-al-raqm-al-madani`](https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-al-kuwayt-al-raqm-al-madani
```

Or in a Gemfile:

```ruby
gem "publicprojects-al-kuwayt-al-raqm-al-madani"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/al_kuwayt_al_raqm_al_madani"`; everything lives in the module `PublicProjects::AlKuwaytAlRaqmAlMadani`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/al_kuwayt_al_raqm_al_madani"

# A well-formed value passes.
PublicProjects::AlKuwaytAlRaqmAlMadani.validate("290011501239") # => nil
PublicProjects::AlKuwaytAlRaqmAlMadani.valid?("290011501239") # => true

# A malformed value fails with the rule it broke.
PublicProjects::AlKuwaytAlRaqmAlMadani.validate("§90011501239") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/al_kuwayt_al_raqm_al_madani"

typed = "290011501239"
PublicProjects::AlKuwaytAlRaqmAlMadani.validate(typed) # => nil
PublicProjects::AlKuwaytAlRaqmAlMadani.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/al_kuwayt_al_raqm_al_madani"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::AlKuwaytAlRaqmAlMadani.validate("§90011501239")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/al_kuwayt_al_raqm_al_madani"

number = PublicProjects::AlKuwaytAlRaqmAlMadani::Identifier.parse("290011501239")
number.value # => "290011501239"
number.to_s # => "290011501239"
"stored #{number.value.length} characters" # => "stored 12 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/al_kuwayt_al_raqm_al_madani"

PublicProjects::AlKuwaytAlRaqmAlMadani.compact("290011501239") # => "290011501239"
```

### 5. Check many values at once

```ruby
require "publicprojects/al_kuwayt_al_raqm_al_madani"

inputs = ["290011501239", "§90011501239", ""]
inputs.select { |value| PublicProjects::AlKuwaytAlRaqmAlMadani.valid?(value) } # => ["290011501239"]
inputs.count { |value| PublicProjects::AlKuwaytAlRaqmAlMadani.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/al_kuwayt_al_raqm_al_madani"

error =
  begin
    PublicProjects::AlKuwaytAlRaqmAlMadani::Identifier.parse("§90011501239")
  rescue PublicProjects::AlKuwaytAlRaqmAlMadani::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::AlKuwaytAlRaqmAlMadani.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::AlKuwaytAlRaqmAlMadani::Identifier.try_parse("§90011501239") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `290011501239` | `nil` |
| `29001150123` | `:length` |
| `190011501239` | `:structure` |
| `290013501239` | `:date` |
| `290011501238` | `:checksum` |
| `290011501247` | `nil` |
| `000000000027` | `:structure` |
| `§90011501239` | `:characters` |

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Validation rules

Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§90011501239` |
| `:length` | too few or too many characters once separators are removed | `29001150123` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `190011501239` |
| `:date` | the embedded date of birth is not a real calendar date | `290013501239` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `290011501238` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::AlKuwaytAlRaqmAlMadani.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::AlKuwaytAlRaqmAlMadani.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::AlKuwaytAlRaqmAlMadani.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::AlKuwaytAlRaqmAlMadani.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::AlKuwaytAlRaqmAlMadani::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::AlKuwaytAlRaqmAlMadani::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::AlKuwaytAlRaqmAlMadani::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `al-kuwayt-al-raqm-al-madani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
