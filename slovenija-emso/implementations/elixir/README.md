# slovenija-emso-with-elixir

Validate the **Unique Master Citizen Number (EMŠO)** of **Slovenia** — Enotna Matična Številka Občana (EMŠO) (Slovenija) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`slovenija-emso`](https://github.com/publicprojects-io/slovenija-emso/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

**Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

| | |
|---|---|
| Country | Slovenia (Slovenija), ISO 3166 code `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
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
    {:slovenija_emso, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.SlovenijaEmso`.

## Quick start

```elixir
iex> alias PublicProjects.SlovenijaEmso
iex> SlovenijaEmso.validate("0101006500006")
:ok
iex> SlovenijaEmso.valid?("0101006500006")
true
iex> SlovenijaEmso.validate("§101006500006")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.SlovenijaEmso
iex> typed = "0101006500006"
iex> SlovenijaEmso.validate(typed)
:ok
iex> SlovenijaEmso.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.SlovenijaEmso
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(SlovenijaEmso.validate("§101006500006"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.SlovenijaEmso
iex> {:ok, id} = SlovenijaEmso.parse("0101006500006")
iex> to_string(id)
"0101006500006"
iex> byte_size(to_string(id))
13
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.SlovenijaEmso
iex> SlovenijaEmso.compact("0101006500006")
"0101006500006"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.SlovenijaEmso
iex> Enum.split_with(["0101006500006", "§101006500006", ""], &SlovenijaEmso.valid?/1)
{["0101006500006"], ["§101006500006", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.SlovenijaEmso
iex> SlovenijaEmso.parse("§101006500006")
{:error, :characters}
iex> SlovenijaEmso.parse!("§101006500006")
** (PublicProjects.SlovenijaEmso.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `0101006500006` | `:ok` |
| `0101006500007` | `{:error, :checksum}` |
| `3102006500006` | `{:error, :date}` |
| `010100650000` | `{:error, :length}` |
| `010100650000x` | `{:error, :characters}` |
| `2902000500004` | `:ok` |
| `0101006500030` | `:ok` |
| `0101006500090` | `{:error, :checksum}` |
| `2902900500004` | `{:error, :date}` |
| `§101006500006` | `{:error, :characters}` |

## Format

13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

## Validation rules

Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `010100650000x` |
| `:length` | too few or too many characters once separators are removed | `010100650000` |
| `:date` | the embedded date of birth is not a real calendar date | `3102006500006` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101006500007` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.SlovenijaEmso{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.SlovenijaEmso{}`, or raises `PublicProjects.SlovenijaEmso.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.SlovenijaEmso{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.SlovenijaEmso.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.SlovenijaEmso` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `slovenija-emso` for every input.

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

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- [Specification](spec/index.md)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
