# lietuva-asmens-kodas-with-ruby

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
gem install publicprojects-lietuva-asmens-kodas
```

Or in a Gemfile:

```ruby
gem "publicprojects-lietuva-asmens-kodas"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/lietuva_asmens_kodas"`; everything lives in the module `PublicProjects::LietuvaAsmensKodas`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/lietuva_asmens_kodas"

# A well-formed value passes.
PublicProjects::LietuvaAsmensKodas.validate("33309240064") # => nil
PublicProjects::LietuvaAsmensKodas.valid?("33309240064") # => true

# A malformed value fails with the rule it broke.
PublicProjects::LietuvaAsmensKodas.validate("§3309240064") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/lietuva_asmens_kodas"

typed = "33309240064"
PublicProjects::LietuvaAsmensKodas.validate(typed) # => nil
PublicProjects::LietuvaAsmensKodas.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/lietuva_asmens_kodas"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::LietuvaAsmensKodas.validate("§3309240064")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/lietuva_asmens_kodas"

number = PublicProjects::LietuvaAsmensKodas::Identifier.parse("33309240064")
number.value # => "33309240064"
number.to_s # => "33309240064"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/lietuva_asmens_kodas"

PublicProjects::LietuvaAsmensKodas.compact("33309240064") # => "33309240064"
```

### 5. Check many values at once

```ruby
require "publicprojects/lietuva_asmens_kodas"

inputs = ["33309240064", "§3309240064", ""]
inputs.select { |value| PublicProjects::LietuvaAsmensKodas.valid?(value) } # => ["33309240064"]
inputs.count { |value| PublicProjects::LietuvaAsmensKodas.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/lietuva_asmens_kodas"

error =
  begin
    PublicProjects::LietuvaAsmensKodas::Identifier.parse("§3309240064")
  rescue PublicProjects::LietuvaAsmensKodas::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::LietuvaAsmensKodas.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::LietuvaAsmensKodas::Identifier.try_parse("§3309240064") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `33309240064` | `nil` |
| `39001010841` | `nil` |
| `39001010590` | `nil` |
| `3900101000` | `:length` |
| `3900101000x` | `:characters` |
| `03309240064` | `:structure` |
| `33319240064` | `:date` |
| `13309240064` | `:checksum` |
| `§3309240064` | `:characters` |

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Validation rules

Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3900101000x` |
| `:length` | too few or too many characters once separators are removed | `3900101000` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `03309240064` |
| `:date` | the embedded date of birth is not a real calendar date | `33319240064` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `13309240064` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::LietuvaAsmensKodas.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::LietuvaAsmensKodas.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::LietuvaAsmensKodas.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::LietuvaAsmensKodas.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::LietuvaAsmensKodas::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::LietuvaAsmensKodas::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::LietuvaAsmensKodas::KINDS` | The five error kinds, in order. |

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
- **Same as Rust.** Results match the Rust crate `lietuva-asmens-kodas` for every input.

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

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- [Specification](spec/index.md)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
