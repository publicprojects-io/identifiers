# espana-codigo-de-identificacion-fiscal-with-elixir

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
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
    {:espana_codigo_de_identificacion_fiscal, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.EspanaCodigoDeIdentificacionFiscal`.

## Quick start

```elixir
iex> alias PublicProjects.EspanaCodigoDeIdentificacionFiscal
iex> EspanaCodigoDeIdentificacionFiscal.validate("12345678Z")
:ok
iex> EspanaCodigoDeIdentificacionFiscal.valid?("12345678Z")
true
iex> EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.EspanaCodigoDeIdentificacionFiscal
iex> typed = "12345678Z"
iex> EspanaCodigoDeIdentificacionFiscal.validate(typed)
:ok
iex> EspanaCodigoDeIdentificacionFiscal.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.EspanaCodigoDeIdentificacionFiscal
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.EspanaCodigoDeIdentificacionFiscal
iex> {:ok, id} = EspanaCodigoDeIdentificacionFiscal.parse("12345678Z")
iex> to_string(id)
"12345678Z"
iex> byte_size(to_string(id))
9
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.EspanaCodigoDeIdentificacionFiscal
iex> EspanaCodigoDeIdentificacionFiscal.compact("12345678Z")
"12345678Z"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.EspanaCodigoDeIdentificacionFiscal
iex> Enum.split_with(["12345678Z", "§2345678Z", ""], &EspanaCodigoDeIdentificacionFiscal.valid?/1)
{["12345678Z"], ["§2345678Z", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.EspanaCodigoDeIdentificacionFiscal
iex> EspanaCodigoDeIdentificacionFiscal.parse("§2345678Z")
{:error, :characters}
iex> EspanaCodigoDeIdentificacionFiscal.parse!("§2345678Z")
** (PublicProjects.EspanaCodigoDeIdentificacionFiscal.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678Z` | `:ok` |
| `00000000T` | `:ok` |
| `00000022E` | `:ok` |
| `12345678A` | `{:error, :checksum}` |
| `12345678U` | `{:error, :checksum}` |
| `1234567Z` | `{:error, :length}` |
| `12345678z` | `{:error, :characters}` |
| `X2345678Z` | `{:error, :structure}` |
| `99111222J` | `:ok` |
| `99111222M` | `{:error, :checksum}` |
| `§2345678Z` | `{:error, :characters}` |

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Validation rules

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678z` |
| `:length` | too few or too many characters once separators are removed | `1234567Z` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `X2345678Z` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `12345678A` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.EspanaCodigoDeIdentificacionFiscal{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.EspanaCodigoDeIdentificacionFiscal{}`, or raises `PublicProjects.EspanaCodigoDeIdentificacionFiscal.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.EspanaCodigoDeIdentificacionFiscal{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.EspanaCodigoDeIdentificacionFiscal.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.EspanaCodigoDeIdentificacionFiscal` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `espana-codigo-de-identificacion-fiscal` for every input.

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

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- [Specification](spec/index.md)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
