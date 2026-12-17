# bharat-permanent-account-number-with-ruby

Validate the **Permanent Account Number (PAN)** of **India** — Permanent Account Number (PAN) (भारत (Bhārat)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`bharat-permanent-account-number`](https://github.com/publicprojects-io/bharat-permanent-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

**Where to find it:** Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-bharat-permanent-account-number
```

Or in a Gemfile:

```ruby
gem "publicprojects-bharat-permanent-account-number"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/bharat_permanent_account_number"`; everything lives in the module `PublicProjects::BharatPermanentAccountNumber`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/bharat_permanent_account_number"

# A well-formed value passes.
PublicProjects::BharatPermanentAccountNumber.validate("ABCPE1234F") # => nil
PublicProjects::BharatPermanentAccountNumber.valid?("ABCPE1234F") # => true

# A malformed value fails with the rule it broke.
PublicProjects::BharatPermanentAccountNumber.validate("§BCPE1234F") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/bharat_permanent_account_number"

typed = "ABCPE1234F"
PublicProjects::BharatPermanentAccountNumber.validate(typed) # => nil
PublicProjects::BharatPermanentAccountNumber.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/bharat_permanent_account_number"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::BharatPermanentAccountNumber.validate("§BCPE1234F")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/bharat_permanent_account_number"

number = PublicProjects::BharatPermanentAccountNumber::Identifier.parse("ABCPE1234F")
number.value # => "ABCPE1234F"
number.to_s # => "ABCPE1234F"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/bharat_permanent_account_number"

PublicProjects::BharatPermanentAccountNumber.compact("ABCPE1234F") # => "ABCPE1234F"
```

### 5. Check many values at once

```ruby
require "publicprojects/bharat_permanent_account_number"

inputs = ["ABCPE1234F", "§BCPE1234F", ""]
inputs.select { |value| PublicProjects::BharatPermanentAccountNumber.valid?(value) } # => ["ABCPE1234F"]
inputs.count { |value| PublicProjects::BharatPermanentAccountNumber.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/bharat_permanent_account_number"

error =
  begin
    PublicProjects::BharatPermanentAccountNumber::Identifier.parse("§BCPE1234F")
  rescue PublicProjects::BharatPermanentAccountNumber::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::BharatPermanentAccountNumber.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::BharatPermanentAccountNumber::Identifier.try_parse("§BCPE1234F") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ABCPE1234F` | `nil` |
| `ABCPE1234` | `:length` |
| `ABCPE12345` | `:structure` |
| `ABCXE1234F` | `:structure` |
| `ABCPE0000F` | `:structure` |
| `ABCCE1234F` | `nil` |
| `§BCPE1234F` | `:characters` |

## Format

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Validation rules

Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BCPE1234F` |
| `:length` | too few or too many characters once separators are removed | `ABCPE1234` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `ABCPE12345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::BharatPermanentAccountNumber.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::BharatPermanentAccountNumber.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::BharatPermanentAccountNumber.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::BharatPermanentAccountNumber.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::BharatPermanentAccountNumber::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::BharatPermanentAccountNumber::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::BharatPermanentAccountNumber::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `bharat-permanent-account-number` for every input.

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

- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
- [Specification](spec/index.md)
- Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
