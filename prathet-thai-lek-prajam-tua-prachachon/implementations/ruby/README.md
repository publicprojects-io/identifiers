# prathet-thai-lek-prajam-tua-prachachon-with-ruby

Validate the **National Identification Number** of **Thailand** — เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) (ประเทศไทย (Prathet Thai)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`prathet-thai-lek-prajam-tua-prachachon`](https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

**Where to find it:** Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

| | |
|---|---|
| Country | Thailand (ประเทศไทย (Prathet Thai)), ISO 3166 code `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-prathet-thai-lek-prajam-tua-prachachon
```

Or in a Gemfile:

```ruby
gem "publicprojects-prathet-thai-lek-prajam-tua-prachachon"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/prathet_thai_lek_prajam_tua_prachachon"`; everything lives in the module `PublicProjects::PrathetThaiLekPrajamTuaPrachachon`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/prathet_thai_lek_prajam_tua_prachachon"

# A well-formed value passes.
PublicProjects::PrathetThaiLekPrajamTuaPrachachon.validate("1-1017-00203-51-4") # => nil
PublicProjects::PrathetThaiLekPrajamTuaPrachachon.valid?("1-1017-00203-51-4") # => true

# A malformed value fails with the rule it broke.
PublicProjects::PrathetThaiLekPrajamTuaPrachachon.validate("§-1017-00203-51-4") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/prathet_thai_lek_prajam_tua_prachachon"

typed = "1-1017-00203-51-4"
PublicProjects::PrathetThaiLekPrajamTuaPrachachon.validate(typed) # => nil
PublicProjects::PrathetThaiLekPrajamTuaPrachachon.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/prathet_thai_lek_prajam_tua_prachachon"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::PrathetThaiLekPrajamTuaPrachachon.validate("§-1017-00203-51-4")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/prathet_thai_lek_prajam_tua_prachachon"

number = PublicProjects::PrathetThaiLekPrajamTuaPrachachon::Identifier.parse("1-1017-00203-51-4")
number.value # => "1101700203514"
number.to_s # => "1101700203514"
"stored #{number.value.length} characters" # => "stored 13 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/prathet_thai_lek_prajam_tua_prachachon"

PublicProjects::PrathetThaiLekPrajamTuaPrachachon.compact("1-1017-00203-51-4") # => "1101700203514"
```

### 5. Check many values at once

```ruby
require "publicprojects/prathet_thai_lek_prajam_tua_prachachon"

inputs = ["1-1017-00203-51-4", "§-1017-00203-51-4", ""]
inputs.select { |value| PublicProjects::PrathetThaiLekPrajamTuaPrachachon.valid?(value) } # => ["1-1017-00203-51-4"]
inputs.count { |value| PublicProjects::PrathetThaiLekPrajamTuaPrachachon.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/prathet_thai_lek_prajam_tua_prachachon"

error =
  begin
    PublicProjects::PrathetThaiLekPrajamTuaPrachachon::Identifier.parse("§-1017-00203-51-4")
  rescue PublicProjects::PrathetThaiLekPrajamTuaPrachachon::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::PrathetThaiLekPrajamTuaPrachachon.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::PrathetThaiLekPrajamTuaPrachachon::Identifier.try_parse("§-1017-00203-51-4") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1-1017-00203-51-4` | `nil` |
| `1-1017-00207-03-0` | `nil` |
| `1-1017-00207-03` | `:length` |
| `0101700203514` | `:checksum` |
| `§-1017-00203-51-4` | `:characters` |

## Format

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Validation rules

Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-1017-00203-51-4` |
| `:length` | too few or too many characters once separators are removed | `1-1017-00207-03` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101700203514` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::PrathetThaiLekPrajamTuaPrachachon.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::PrathetThaiLekPrajamTuaPrachachon.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::PrathetThaiLekPrajamTuaPrachachon.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::PrathetThaiLekPrajamTuaPrachachon.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::PrathetThaiLekPrajamTuaPrachachon::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::PrathetThaiLekPrajamTuaPrachachon::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::PrathetThaiLekPrajamTuaPrachachon::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `prathet-thai-lek-prajam-tua-prachachon` for every input.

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

- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)
- [Specification](spec/index.md)
- Lily Design System `prathet-thai-lek-prajam-tua-prachachon-input` and `prathet-thai-lek-prajam-tua-prachachon-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
