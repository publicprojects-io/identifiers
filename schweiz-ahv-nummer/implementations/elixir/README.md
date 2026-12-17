# schweiz-ahv-nummer-with-elixir

Validate the **Swiss Social Security Number (AHV/AVS Number)** of **Switzerland** — AHV-Nummer / Numéro AVS (Schweiz / Suisse / Svizzera) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`schweiz-ahv-nummer`](https://github.com/publicprojects-io/schweiz-ahv-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

**Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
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
    {:schweiz_ahv_nummer, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.SchweizAhvNummer`.

## Quick start

```elixir
iex> alias PublicProjects.SchweizAhvNummer
iex> SchweizAhvNummer.validate("756.9217.0769.85")
:ok
iex> SchweizAhvNummer.valid?("756.9217.0769.85")
true
iex> SchweizAhvNummer.validate("§56.9217.0769.85")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.SchweizAhvNummer
iex> typed = "756.9217.0769.85"
iex> SchweizAhvNummer.validate(typed)
:ok
iex> SchweizAhvNummer.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.SchweizAhvNummer
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(SchweizAhvNummer.validate("§56.9217.0769.85"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.SchweizAhvNummer
iex> {:ok, id} = SchweizAhvNummer.parse("756.9217.0769.85")
iex> to_string(id)
"7569217076985"
iex> byte_size(to_string(id))
13
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.SchweizAhvNummer
iex> SchweizAhvNummer.compact("756.9217.0769.85")
"7569217076985"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.SchweizAhvNummer
iex> Enum.split_with(["756.9217.0769.85", "§56.9217.0769.85", ""], &SchweizAhvNummer.valid?/1)
{["756.9217.0769.85"], ["§56.9217.0769.85", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.SchweizAhvNummer
iex> SchweizAhvNummer.parse("§56.9217.0769.85")
{:error, :characters}
iex> SchweizAhvNummer.parse!("§56.9217.0769.85")
** (PublicProjects.SchweizAhvNummer.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `756.9217.0769.85` | `:ok` |
| `756.9217.0769.84` | `{:error, :checksum}` |
| `757.9217.0769.85` | `{:error, :structure}` |
| `756.9217.0769.8` | `{:error, :length}` |
| `756.9217.0769.8x` | `{:error, :characters}` |
| `756.9217.0706.00` | `:ok` |
| `755.9217.0769.85` | `{:error, :structure}` |
| `§56.9217.0769.85` | `{:error, :characters}` |

## Format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Validation rules

Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `756.9217.0769.8x` |
| `:length` | too few or too many characters once separators are removed | `756.9217.0769.8` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `757.9217.0769.85` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `756.9217.0769.84` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.SchweizAhvNummer{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.SchweizAhvNummer{}`, or raises `PublicProjects.SchweizAhvNummer.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.SchweizAhvNummer{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.SchweizAhvNummer.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.SchweizAhvNummer` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `schweiz-ahv-nummer` for every input.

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

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- [Specification](spec/index.md)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
