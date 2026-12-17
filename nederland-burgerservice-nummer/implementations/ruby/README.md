# nederland-burgerservice-nummer-with-ruby

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`nederland-burgerservice-nummer`](https://github.com/publicprojects-io/nederland-burgerservice-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-nederland-burgerservice-nummer
```

Or in a Gemfile:

```ruby
gem "publicprojects-nederland-burgerservice-nummer"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/nederland_burgerservice_nummer"`; everything lives in the module `PublicProjects::NederlandBurgerserviceNummer`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/nederland_burgerservice_nummer"

# A well-formed value passes.
PublicProjects::NederlandBurgerserviceNummer.validate("111222333") # => nil
PublicProjects::NederlandBurgerserviceNummer.valid?("111222333") # => true

# A malformed value fails with the rule it broke.
PublicProjects::NederlandBurgerserviceNummer.validate("§11222333") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/nederland_burgerservice_nummer"

typed = "111222333"
PublicProjects::NederlandBurgerserviceNummer.validate(typed) # => nil
PublicProjects::NederlandBurgerserviceNummer.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/nederland_burgerservice_nummer"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::NederlandBurgerserviceNummer.validate("§11222333")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/nederland_burgerservice_nummer"

number = PublicProjects::NederlandBurgerserviceNummer::Identifier.parse("111222333")
number.value # => "111222333"
number.to_s # => "111222333"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/nederland_burgerservice_nummer"

PublicProjects::NederlandBurgerserviceNummer.compact("111222333") # => "111222333"
```

### 5. Check many values at once

```ruby
require "publicprojects/nederland_burgerservice_nummer"

inputs = ["111222333", "§11222333", ""]
inputs.select { |value| PublicProjects::NederlandBurgerserviceNummer.valid?(value) } # => ["111222333"]
inputs.count { |value| PublicProjects::NederlandBurgerserviceNummer.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/nederland_burgerservice_nummer"

error =
  begin
    PublicProjects::NederlandBurgerserviceNummer::Identifier.parse("§11222333")
  rescue PublicProjects::NederlandBurgerserviceNummer::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::NederlandBurgerserviceNummer.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::NederlandBurgerserviceNummer::Identifier.try_parse("§11222333") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111222333` | `nil` |
| `111222334` | `:checksum` |
| `000000000` | `:checksum` |
| `11122233` | `:length` |
| `11122233a` | `:characters` |
| `§11222333` | `:characters` |

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Validation rules

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11122233a` |
| `:length` | too few or too many characters once separators are removed | `11122233` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `111222334` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::NederlandBurgerserviceNummer.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::NederlandBurgerserviceNummer.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::NederlandBurgerserviceNummer.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::NederlandBurgerserviceNummer.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::NederlandBurgerserviceNummer::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::NederlandBurgerserviceNummer::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::NederlandBurgerserviceNummer::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `nederland-burgerservice-nummer` for every input.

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

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- [Specification](spec/index.md)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
