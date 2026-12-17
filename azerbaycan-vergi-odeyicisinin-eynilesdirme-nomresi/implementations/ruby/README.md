# azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-ruby

Validate the **Taxpayer Identification Number (VOEN)** of **Azerbaijan** — Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) (Azərbaycan) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`](https://github.com/publicprojects-io/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

**Where to find it:** Printed on the taxpayer registration certificate and on invoices, and searchable in the State Tax Service taxpayer register.

| | |
|---|---|
| Country | Azerbaijan (Azərbaycan), ISO 3166 code `AZ` |
| Identifier | Taxpayer Identification Number (VOEN) |
| Native name | Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
```

Or in a Gemfile:

```ruby
gem "publicprojects-azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"`; everything lives in the module `PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"

# A well-formed value passes.
PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate("1400057421") # => nil
PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.valid?("1400057421") # => true

# A malformed value fails with the rule it broke.
PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate("§400057421") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"

typed = "1400057421"
PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate(typed) # => nil
PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate("§400057421")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"

number = PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Identifier.parse("1400057421")
number.value # => "1400057421"
number.to_s # => "1400057421"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"

PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.compact("1400057421") # => "1400057421"
```

### 5. Check many values at once

```ruby
require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"

inputs = ["1400057421", "§400057421", ""]
inputs.select { |value| PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.valid?(value) } # => ["1400057421"]
inputs.count { |value| PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"

error =
  begin
    PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Identifier.parse("§400057421")
  rescue PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Identifier.try_parse("§400057421") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1400057421` | `nil` |
| `140005742` | `:length` |
| `1400057423` | `:structure` |
| `1525855852` | `nil` |
| `§400057421` | `:characters` |

## Format

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

## Validation rules

Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§400057421` |
| `:length` | too few or too many characters once separators are removed | `140005742` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1400057423` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-input` and `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
