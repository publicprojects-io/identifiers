# polska-numer-identyfikacji-podatkowej-with-ruby

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`polska-numer-identyfikacji-podatkowej`](https://github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-polska-numer-identyfikacji-podatkowej
```

Or in a Gemfile:

```ruby
gem "publicprojects-polska-numer-identyfikacji-podatkowej"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/polska_numer_identyfikacji_podatkowej"`; everything lives in the module `PublicProjects::PolskaNumerIdentyfikacjiPodatkowej`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/polska_numer_identyfikacji_podatkowej"

# A well-formed value passes.
PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.validate("123-456-32-18") # => nil
PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.valid?("123-456-32-18") # => true

# A malformed value fails with the rule it broke.
PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.validate("§23-456-32-18") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/polska_numer_identyfikacji_podatkowej"

typed = "123-456-32-18"
PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.validate(typed) # => nil
PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/polska_numer_identyfikacji_podatkowej"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.validate("§23-456-32-18")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/polska_numer_identyfikacji_podatkowej"

number = PublicProjects::PolskaNumerIdentyfikacjiPodatkowej::Identifier.parse("123-456-32-18")
number.value # => "1234563218"
number.to_s # => "1234563218"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/polska_numer_identyfikacji_podatkowej"

PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.compact("123-456-32-18") # => "1234563218"
```

### 5. Check many values at once

```ruby
require "publicprojects/polska_numer_identyfikacji_podatkowej"

inputs = ["123-456-32-18", "§23-456-32-18", ""]
inputs.select { |value| PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.valid?(value) } # => ["123-456-32-18"]
inputs.count { |value| PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/polska_numer_identyfikacji_podatkowej"

error =
  begin
    PublicProjects::PolskaNumerIdentyfikacjiPodatkowej::Identifier.parse("§23-456-32-18")
  rescue PublicProjects::PolskaNumerIdentyfikacjiPodatkowej::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::PolskaNumerIdentyfikacjiPodatkowej::Identifier.try_parse("§23-456-32-18") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-456-32-18` | `nil` |
| `526-025-02-74` | `nil` |
| `526-025-02` | `:length` |
| `0234563218` | `:checksum` |
| `§23-456-32-18` | `:characters` |

## Format

10 numeric digits used for tax identification.

## Validation rules

Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§23-456-32-18` |
| `:length` | too few or too many characters once separators are removed | `526-025-02` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0234563218` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::PolskaNumerIdentyfikacjiPodatkowej.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::PolskaNumerIdentyfikacjiPodatkowej::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::PolskaNumerIdentyfikacjiPodatkowej::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::PolskaNumerIdentyfikacjiPodatkowej::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `polska-numer-identyfikacji-podatkowej` for every input.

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

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- [Specification](spec/index.md)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
