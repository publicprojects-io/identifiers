# ecuador-cedula-de-identidad-with-elixir

Validate the **Identity Card Number** of **Ecuador** — Cédula de Identidad (Ecuador) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

| | |
|---|---|
| Country | Ecuador, ISO 3166 code `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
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
    {:ecuador_cedula_de_identidad, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.EcuadorCedulaDeIdentidad`.

## Quick start

```elixir
iex> alias PublicProjects.EcuadorCedulaDeIdentidad
iex> EcuadorCedulaDeIdentidad.validate("1710034065")
:ok
iex> EcuadorCedulaDeIdentidad.valid?("1710034065")
true
iex> EcuadorCedulaDeIdentidad.validate("§710034065")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.EcuadorCedulaDeIdentidad
iex> typed = "1710034065"
iex> EcuadorCedulaDeIdentidad.validate(typed)
:ok
iex> EcuadorCedulaDeIdentidad.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.EcuadorCedulaDeIdentidad
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(EcuadorCedulaDeIdentidad.validate("§710034065"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.EcuadorCedulaDeIdentidad
iex> {:ok, id} = EcuadorCedulaDeIdentidad.parse("1710034065")
iex> to_string(id)
"1710034065"
iex> byte_size(to_string(id))
10
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.EcuadorCedulaDeIdentidad
iex> EcuadorCedulaDeIdentidad.compact("1710034065")
"1710034065"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.EcuadorCedulaDeIdentidad
iex> Enum.split_with(["1710034065", "§710034065", ""], &EcuadorCedulaDeIdentidad.valid?/1)
{["1710034065"], ["§710034065", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.EcuadorCedulaDeIdentidad
iex> EcuadorCedulaDeIdentidad.parse("§710034065")
{:error, :characters}
iex> EcuadorCedulaDeIdentidad.parse!("§710034065")
** (PublicProjects.EcuadorCedulaDeIdentidad.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1710034065` | `:ok` |
| `1710034066` | `{:error, :checksum}` |
| `9910034065` | `{:error, :structure}` |
| `1760034065` | `{:error, :structure}` |
| `171003406` | `{:error, :length}` |
| `171003406x` | `{:error, :characters}` |
| `3010034068` | `:ok` |
| `2510034065` | `{:error, :structure}` |
| `§710034065` | `{:error, :characters}` |

## Format

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

## Validation rules

Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `171003406x` |
| `:length` | too few or too many characters once separators are removed | `171003406` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `9910034065` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1710034066` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.EcuadorCedulaDeIdentidad{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.EcuadorCedulaDeIdentidad{}`, or raises `PublicProjects.EcuadorCedulaDeIdentidad.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.EcuadorCedulaDeIdentidad{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.EcuadorCedulaDeIdentidad.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.EcuadorCedulaDeIdentidad` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `ecuador-cedula-de-identidad` for every input.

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

- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)
- [Specification](spec/index.md)
- Lily Design System `ecuador-cedula-de-identidad-input` and `ecuador-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
