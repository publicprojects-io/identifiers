# singapore-national-registration-identity-card-with-elixir

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`singapore-national-registration-identity-card`](https://github.com/publicprojects-io/singapore-national-registration-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Add the package to the dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:singapore_national_registration_identity_card, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.SingaporeNationalRegistrationIdentityCard`.

## Quick start

```elixir
iex> alias PublicProjects.SingaporeNationalRegistrationIdentityCard
iex> SingaporeNationalRegistrationIdentityCard.validate("S1234567D")
:ok
iex> SingaporeNationalRegistrationIdentityCard.valid?("S1234567D")
true
iex> SingaporeNationalRegistrationIdentityCard.validate("§1234567D")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.SingaporeNationalRegistrationIdentityCard
iex> typed = "S1234567D"
iex> SingaporeNationalRegistrationIdentityCard.validate(typed)
:ok
iex> SingaporeNationalRegistrationIdentityCard.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.SingaporeNationalRegistrationIdentityCard
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(SingaporeNationalRegistrationIdentityCard.validate("§1234567D"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.SingaporeNationalRegistrationIdentityCard
iex> {:ok, id} = SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
iex> to_string(id)
"S1234567D"
iex> byte_size(to_string(id))
9
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.SingaporeNationalRegistrationIdentityCard
iex> SingaporeNationalRegistrationIdentityCard.compact("S1234567D")
"S1234567D"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.SingaporeNationalRegistrationIdentityCard
iex> Enum.split_with(["S1234567D", "§1234567D", ""], &SingaporeNationalRegistrationIdentityCard.valid?/1)
{["S1234567D"], ["§1234567D", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.SingaporeNationalRegistrationIdentityCard
iex> SingaporeNationalRegistrationIdentityCard.parse("§1234567D")
{:error, :characters}
iex> SingaporeNationalRegistrationIdentityCard.parse!("§1234567D")
** (PublicProjects.SingaporeNationalRegistrationIdentityCard.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `S1234567D` | `:ok` |
| `T1234567J` | `:ok` |
| `F1234567N` | `:ok` |
| `G1234567X` | `:ok` |
| `S1234567` | `{:error, :length}` |
| `01234567D` | `{:error, :structure}` |
| `F1234567D` | `{:error, :checksum}` |
| `§1234567D` | `{:error, :characters}` |

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Validation rules

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567D` |
| `:length` | too few or too many characters once separators are removed | `S1234567` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567D` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `F1234567D` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.SingaporeNationalRegistrationIdentityCard{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.SingaporeNationalRegistrationIdentityCard{}`, or raises `PublicProjects.SingaporeNationalRegistrationIdentityCard.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.SingaporeNationalRegistrationIdentityCard{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.SingaporeNationalRegistrationIdentityCard.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.SingaporeNationalRegistrationIdentityCard` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `singapore-national-registration-identity-card` for every input.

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
mix test                          # unit tests, doctests, worked examples and the README examples
mix compile --warnings-as-errors
mix format --check-formatted
```

## References

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
