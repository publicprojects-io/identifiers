# mexico-clave-unica-de-registro-de-poblacion-with-elixir

Validate the **Unique Population Registry Code (CURP)** of **Mexico** — Clave Única de Registro de Población (CURP) (México) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`mexico-clave-unica-de-registro-de-poblacion`](https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

**Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

| | |
|---|---|
| Country | Mexico (México), ISO 3166 code `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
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
    {:mexico_clave_unica_de_registro_de_poblacion, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion`.

## Quick start

```elixir
iex> alias PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion
iex> MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00")
:ok
iex> MexicoClaveUnicaDeRegistroDePoblacion.valid?("GODE561231HDFRRN00")
true
iex> MexicoClaveUnicaDeRegistroDePoblacion.validate("§ODE561231HDFRRN00")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion
iex> typed = "GODE561231HDFRRN00"
iex> MexicoClaveUnicaDeRegistroDePoblacion.validate(typed)
:ok
iex> MexicoClaveUnicaDeRegistroDePoblacion.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(MexicoClaveUnicaDeRegistroDePoblacion.validate("§ODE561231HDFRRN00"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion
iex> {:ok, id} = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00")
iex> to_string(id)
"GODE561231HDFRRN00"
iex> byte_size(to_string(id))
18
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion
iex> MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00")
"GODE561231HDFRRN00"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion
iex> Enum.split_with(["GODE561231HDFRRN00", "§ODE561231HDFRRN00", ""], &MexicoClaveUnicaDeRegistroDePoblacion.valid?/1)
{["GODE561231HDFRRN00"], ["§ODE561231HDFRRN00", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion
iex> MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00")
{:error, :characters}
iex> MexicoClaveUnicaDeRegistroDePoblacion.parse!("§ODE561231HDFRRN00")
** (PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `GODE561231HDFRRN00` | `:ok` |
| `HEGG560427MVZRRL04` | `:ok` |
| `GODE561231HDFRRN0` | `{:error, :length}` |
| `0ODE561231HDFRRN00` | `{:error, :structure}` |
| `GODE560231HDFRRN00` | `{:error, :date}` |
| `AODE561231HDFRRN00` | `{:error, :checksum}` |
| `GODE560229XDFRRN04` | `:ok` |
| `GODE561231ÑDFRRN00` | `{:error, :structure}` |
| `GODE561231ZDFRRN00` | `{:error, :structure}` |
| `§ODE561231HDFRRN00` | `{:error, :characters}` |

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Validation rules

Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ODE561231HDFRRN00` |
| `:length` | too few or too many characters once separators are removed | `GODE561231HDFRRN0` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0ODE561231HDFRRN00` |
| `:date` | the embedded date of birth is not a real calendar date | `GODE560231HDFRRN00` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `AODE561231HDFRRN00` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion{}`, or raises `PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `mexico-clave-unica-de-registro-de-poblacion` for every input.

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

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- [Specification](spec/index.md)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
