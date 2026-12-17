# espana-tarjeta-sanitaria-individual-with-elixir

Validate the **Individual Health Card (TSI)** of **Spain** — Tarjeta Sanitaria Individual (TSI) (España) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`espana-tarjeta-sanitaria-individual`](https://github.com/publicprojects-io/espana-tarjeta-sanitaria-individual/tree/main/implementations/rust): same rules, same results.

## Introduction

Individual health card issued by the autonomous regional health administrations and INGESA, linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de Salud) and valid throughout Spain's National Health System.

**Where to find it:** Plastic Tarjeta Sanitaria Individual card issued by the regional health service, prescriptions, hospital identity bands, and the Mi Carpeta Ciudadana portal.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Individual Health Card (TSI) |
| Native name | Tarjeta Sanitaria Individual (TSI) |
| Check digit | none published; format rules only |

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
    {:espana_tarjeta_sanitaria_individual, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.EspanaTarjetaSanitariaIndividual`.

## Quick start

```elixir
iex> alias PublicProjects.EspanaTarjetaSanitariaIndividual
iex> EspanaTarjetaSanitariaIndividual.validate("BBBB12345678")
:ok
iex> EspanaTarjetaSanitariaIndividual.valid?("BBBB12345678")
true
iex> EspanaTarjetaSanitariaIndividual.validate("§BBB12345678")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.EspanaTarjetaSanitariaIndividual
iex> typed = "BBBB12345678"
iex> EspanaTarjetaSanitariaIndividual.validate(typed)
:ok
iex> EspanaTarjetaSanitariaIndividual.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.EspanaTarjetaSanitariaIndividual
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(EspanaTarjetaSanitariaIndividual.validate("§BBB12345678"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.EspanaTarjetaSanitariaIndividual
iex> {:ok, id} = EspanaTarjetaSanitariaIndividual.parse("BBBB12345678")
iex> to_string(id)
"BBBB12345678"
iex> byte_size(to_string(id))
12
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.EspanaTarjetaSanitariaIndividual
iex> EspanaTarjetaSanitariaIndividual.compact("BBBB12345678")
"BBBB12345678"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.EspanaTarjetaSanitariaIndividual
iex> Enum.split_with(["BBBB12345678", "§BBB12345678", ""], &EspanaTarjetaSanitariaIndividual.valid?/1)
{["BBBB12345678"], ["§BBB12345678", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.EspanaTarjetaSanitariaIndividual
iex> EspanaTarjetaSanitariaIndividual.parse("§BBB12345678")
{:error, :characters}
iex> EspanaTarjetaSanitariaIndividual.parse!("§BBB12345678")
** (PublicProjects.EspanaTarjetaSanitariaIndividual.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `BBBB12345678` | `:ok` |
| `00000000000000000000` | `{:error, :length}` |
| `§BBB12345678` | `{:error, :characters}` |

## Format

8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS code is 16 characters).

## Validation rules

Upper-case letters and digits. Each regional health service issues its own layout (the national CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is published, so only the characters and a length of 8 to 16 are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BBB12345678` |
| `:length` | too few or too many characters once separators are removed | `00000000000000000000` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.EspanaTarjetaSanitariaIndividual{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.EspanaTarjetaSanitariaIndividual{}`, or raises `PublicProjects.EspanaTarjetaSanitariaIndividual.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.EspanaTarjetaSanitariaIndividual{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.EspanaTarjetaSanitariaIndividual.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.EspanaTarjetaSanitariaIndividual` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `espana-tarjeta-sanitaria-individual` for every input.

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
mix test                          # unit tests, doctests, worked examples and the README examples
mix compile --warnings-as-errors
mix format --check-formatted
```

## References

- [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)
- [Specification](spec/index.md)
- Lily Design System `espana-tarjeta-sanitaria-individual-input` and `espana-tarjeta-sanitaria-individual-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
