# mongol-registriin-dugaar-with-ruby

Validate the **Civil Registration Number** of **Mongolia** — Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Where to find it:** Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-mongol-registriin-dugaar
```

Or in a Gemfile:

```ruby
gem "publicprojects-mongol-registriin-dugaar"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/mongol_registriin_dugaar"`; everything lives in the module `PublicProjects::MongolRegistriinDugaar`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/mongol_registriin_dugaar"

# A well-formed value passes.
PublicProjects::MongolRegistriinDugaar.validate("УБ90010112") # => nil
PublicProjects::MongolRegistriinDugaar.valid?("УБ90010112") # => true

# A malformed value fails with the rule it broke.
PublicProjects::MongolRegistriinDugaar.validate("§Б90010112") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/mongol_registriin_dugaar"

typed = "УБ90010112"
PublicProjects::MongolRegistriinDugaar.validate(typed) # => nil
PublicProjects::MongolRegistriinDugaar.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/mongol_registriin_dugaar"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::MongolRegistriinDugaar.validate("§Б90010112")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/mongol_registriin_dugaar"

number = PublicProjects::MongolRegistriinDugaar::Identifier.parse("УБ90010112")
number.value # => "УБ90010112"
number.to_s # => "УБ90010112"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/mongol_registriin_dugaar"

PublicProjects::MongolRegistriinDugaar.compact("УБ90010112") # => "УБ90010112"
```

### 5. Check many values at once

```ruby
require "publicprojects/mongol_registriin_dugaar"

inputs = ["УБ90010112", "§Б90010112", ""]
inputs.select { |value| PublicProjects::MongolRegistriinDugaar.valid?(value) } # => ["УБ90010112"]
inputs.count { |value| PublicProjects::MongolRegistriinDugaar.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/mongol_registriin_dugaar"

error =
  begin
    PublicProjects::MongolRegistriinDugaar::Identifier.parse("§Б90010112")
  rescue PublicProjects::MongolRegistriinDugaar::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::MongolRegistriinDugaar.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::MongolRegistriinDugaar::Identifier.try_parse("§Б90010112") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `УБ90010112` | `nil` |
| `УБ9001011` | `:length` |
| `У190010112` | `:structure` |
| `УБ90130112` | `:date` |
| `ӨҮ02270934` | `nil` |
| `уб90010112` | `:characters` |
| `UB90010112` | `:characters` |
| `§Б90010112` | `:characters` |

## Format

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

## Validation rules

Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `уб90010112` |
| `:length` | too few or too many characters once separators are removed | `УБ9001011` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `У190010112` |
| `:date` | the embedded date of birth is not a real calendar date | `УБ90130112` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::MongolRegistriinDugaar.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::MongolRegistriinDugaar.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::MongolRegistriinDugaar.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::MongolRegistriinDugaar.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::MongolRegistriinDugaar::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::MongolRegistriinDugaar::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::MongolRegistriinDugaar::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `mongol-registriin-dugaar` for every input.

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
- Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
