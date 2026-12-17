# belgique-numero-de-registre-national-with-ruby

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-belgique-numero-de-registre-national
```

Or in a Gemfile:

```ruby
gem "publicprojects-belgique-numero-de-registre-national"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/belgique_numero_de_registre_national"`; everything lives in the module `PublicProjects::BelgiqueNumeroDeRegistreNational`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/belgique_numero_de_registre_national"

# A well-formed value passes.
PublicProjects::BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28") # => nil
PublicProjects::BelgiqueNumeroDeRegistreNational.valid?("85.07.30-033.28") # => true

# A malformed value fails with the rule it broke.
PublicProjects::BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/belgique_numero_de_registre_national"

typed = "85.07.30-033.28"
PublicProjects::BelgiqueNumeroDeRegistreNational.validate(typed) # => nil
PublicProjects::BelgiqueNumeroDeRegistreNational.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/belgique_numero_de_registre_national"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/belgique_numero_de_registre_national"

number = PublicProjects::BelgiqueNumeroDeRegistreNational::Identifier.parse("85.07.30-033.28")
number.value # => "85073003328"
number.to_s # => "85073003328"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/belgique_numero_de_registre_national"

PublicProjects::BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28") # => "85073003328"
```

### 5. Check many values at once

```ruby
require "publicprojects/belgique_numero_de_registre_national"

inputs = ["85.07.30-033.28", "§5.07.30-033.28", ""]
inputs.select { |value| PublicProjects::BelgiqueNumeroDeRegistreNational.valid?(value) } # => ["85.07.30-033.28"]
inputs.count { |value| PublicProjects::BelgiqueNumeroDeRegistreNational.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/belgique_numero_de_registre_national"

error =
  begin
    PublicProjects::BelgiqueNumeroDeRegistreNational::Identifier.parse("§5.07.30-033.28")
  rescue PublicProjects::BelgiqueNumeroDeRegistreNational::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::BelgiqueNumeroDeRegistreNational.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::BelgiqueNumeroDeRegistreNational::Identifier.try_parse("§5.07.30-033.28") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `nil` |
| `85.07.30-033.29` | `:checksum` |
| `85.19.30-033.28` | `:date` |
| `85.07.32-033.28` | `:date` |
| `85.07.30-000.28` | `:structure` |
| `85.07.30-033.2` | `:length` |
| `85.07.30-033.2x` | `:characters` |
| `20.01.01-001.37` | `nil` |
| `00.01.01-001.05` | `nil` |
| `85.27.30-033.71` | `nil` |
| `85.47.30-033.17` | `nil` |
| `85.00.00-001.38` | `nil` |
| `85.13.01-001.00` | `:date` |
| `85.07.30-000.61` | `:structure` |
| `§5.07.30-033.28` | `:characters` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `:length` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `:date` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::BelgiqueNumeroDeRegistreNational.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::BelgiqueNumeroDeRegistreNational.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::BelgiqueNumeroDeRegistreNational.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::BelgiqueNumeroDeRegistreNational.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::BelgiqueNumeroDeRegistreNational::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::BelgiqueNumeroDeRegistreNational::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::BelgiqueNumeroDeRegistreNational::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
