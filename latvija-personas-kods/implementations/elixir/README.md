# latvija-personas-kods-with-elixir

Validate the **Personal Code** of **Latvia** — Personas kods (Latvija) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

**Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

| | |
|---|---|
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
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
    {:latvija_personas_kods, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.LatvijaPersonasKods`.

## Quick start

```elixir
iex> alias PublicProjects.LatvijaPersonasKods
iex> LatvijaPersonasKods.validate("161175-19997")
:ok
iex> LatvijaPersonasKods.valid?("161175-19997")
true
iex> LatvijaPersonasKods.validate("§61175-19997")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.LatvijaPersonasKods
iex> typed = "161175-19997"
iex> LatvijaPersonasKods.validate(typed)
:ok
iex> LatvijaPersonasKods.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.LatvijaPersonasKods
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(LatvijaPersonasKods.validate("§61175-19997"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.LatvijaPersonasKods
iex> {:ok, id} = LatvijaPersonasKods.parse("161175-19997")
iex> to_string(id)
"16117519997"
iex> byte_size(to_string(id))
11
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.LatvijaPersonasKods
iex> LatvijaPersonasKods.compact("161175-19997")
"16117519997"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.LatvijaPersonasKods
iex> Enum.split_with(["161175-19997", "§61175-19997", ""], &LatvijaPersonasKods.valid?/1)
{["161175-19997"], ["§61175-19997", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.LatvijaPersonasKods
iex> LatvijaPersonasKods.parse("§61175-19997")
{:error, :characters}
iex> LatvijaPersonasKods.parse!("§61175-19997")
** (PublicProjects.LatvijaPersonasKods.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `161175-19997` | `:ok` |
| `32123456789` | `:ok` |
| `161175-19998` | `{:error, :checksum}` |
| `311175-19997` | `{:error, :date}` |
| `161175-39997` | `{:error, :structure}` |
| `161175-1999` | `{:error, :length}` |
| `161175-1999x` | `{:error, :characters}` |
| `32009999999` | `:ok` |
| `290200-20017` | `:ok` |
| `290200-00017` | `{:error, :date}` |
| `§61175-19997` | `{:error, :characters}` |

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Validation rules

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `161175-1999x` |
| `:length` | too few or too many characters once separators are removed | `161175-1999` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `161175-39997` |
| `:date` | the embedded date of birth is not a real calendar date | `311175-19997` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `161175-19998` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.LatvijaPersonasKods{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.LatvijaPersonasKods{}`, or raises `PublicProjects.LatvijaPersonasKods.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.LatvijaPersonasKods{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.LatvijaPersonasKods.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.LatvijaPersonasKods` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `latvija-personas-kods` for every input.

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

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- [Specification](spec/index.md)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
