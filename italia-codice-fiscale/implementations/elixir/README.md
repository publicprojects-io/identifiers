# italia-codice-fiscale-with-elixir

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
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
    {:italia_codice_fiscale, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.ItaliaCodiceFiscale`.

## Quick start

```elixir
iex> alias PublicProjects.ItaliaCodiceFiscale
iex> ItaliaCodiceFiscale.validate("RSSMRA85T10A562S")
:ok
iex> ItaliaCodiceFiscale.valid?("RSSMRA85T10A562S")
true
iex> ItaliaCodiceFiscale.validate("§SSMRA85T10A562S")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.ItaliaCodiceFiscale
iex> typed = "RSSMRA85T10A562S"
iex> ItaliaCodiceFiscale.validate(typed)
:ok
iex> ItaliaCodiceFiscale.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.ItaliaCodiceFiscale
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(ItaliaCodiceFiscale.validate("§SSMRA85T10A562S"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.ItaliaCodiceFiscale
iex> {:ok, id} = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
iex> to_string(id)
"RSSMRA85T10A562S"
iex> byte_size(to_string(id))
16
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.ItaliaCodiceFiscale
iex> ItaliaCodiceFiscale.compact("RSSMRA85T10A562S")
"RSSMRA85T10A562S"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.ItaliaCodiceFiscale
iex> Enum.split_with(["RSSMRA85T10A562S", "§SSMRA85T10A562S", ""], &ItaliaCodiceFiscale.valid?/1)
{["RSSMRA85T10A562S"], ["§SSMRA85T10A562S", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.ItaliaCodiceFiscale
iex> ItaliaCodiceFiscale.parse("§SSMRA85T10A562S")
{:error, :characters}
iex> ItaliaCodiceFiscale.parse!("§SSMRA85T10A562S")
** (PublicProjects.ItaliaCodiceFiscale.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `:ok` |
| `RSSMRA85T10A562T` | `{:error, :checksum}` |
| `RSSMRA85F10A562S` | `{:error, :date}` |
| `RSSMRA85T32A562S` | `{:error, :date}` |
| `1SSMRA85T10A562S` | `{:error, :structure}` |
| `RSSMRA85T10A562` | `{:error, :length}` |
| `rssmra85t10a562s` | `{:error, :characters}` |
| `RSSMRA62B25E205I` | `:ok` |
| `RSSMRA62B25E205Y` | `{:error, :checksum}` |
| `RSSMRA85T50A562W` | `:ok` |
| `RSSMRA85T10A56NH` | `:ok` |
| `RSSMRA85G10A562S` | `{:error, :date}` |
| `RSSMRA85B70A562S` | `{:error, :date}` |
| `RSSMRA85T101562S` | `{:error, :structure}` |
| `§SSMRA85T10A562S` | `{:error, :characters}` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `:length` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `:date` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.ItaliaCodiceFiscale{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.ItaliaCodiceFiscale{}`, or raises `PublicProjects.ItaliaCodiceFiscale.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.ItaliaCodiceFiscale{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.ItaliaCodiceFiscale.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.ItaliaCodiceFiscale` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
