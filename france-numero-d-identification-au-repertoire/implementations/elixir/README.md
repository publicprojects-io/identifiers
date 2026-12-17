# france-numero-d-identification-au-repertoire-with-elixir

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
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
    {:france_numero_d_identification_au_repertoire, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.FranceNumeroDIdentificationAuRepertoire`.

## Quick start

```elixir
iex> alias PublicProjects.FranceNumeroDIdentificationAuRepertoire
iex> FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38")
:ok
iex> FranceNumeroDIdentificationAuRepertoire.valid?("2 55 08 14 168 025 38")
true
iex> FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.FranceNumeroDIdentificationAuRepertoire
iex> typed = "2 55 08 14 168 025 38"
iex> FranceNumeroDIdentificationAuRepertoire.validate(typed)
:ok
iex> FranceNumeroDIdentificationAuRepertoire.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.FranceNumeroDIdentificationAuRepertoire
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.FranceNumeroDIdentificationAuRepertoire
iex> {:ok, id} = FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38")
iex> to_string(id)
"255081416802538"
iex> byte_size(to_string(id))
15
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.FranceNumeroDIdentificationAuRepertoire
iex> FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38")
"255081416802538"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.FranceNumeroDIdentificationAuRepertoire
iex> Enum.split_with(["2 55 08 14 168 025 38", "§ 55 08 14 168 025 38", ""], &FranceNumeroDIdentificationAuRepertoire.valid?/1)
{["2 55 08 14 168 025 38"], ["§ 55 08 14 168 025 38", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.FranceNumeroDIdentificationAuRepertoire
iex> FranceNumeroDIdentificationAuRepertoire.parse("§ 55 08 14 168 025 38")
{:error, :characters}
iex> FranceNumeroDIdentificationAuRepertoire.parse!("§ 55 08 14 168 025 38")
** (PublicProjects.FranceNumeroDIdentificationAuRepertoire.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `:ok` |
| `185072C12345600` | `{:error, :characters}` |
| `1850775123456` | `{:error, :length}` |
| `1850775123456x1` | `{:error, :characters}` |
| `A55081416802538` | `{:error, :structure}` |
| `055081416802538` | `{:error, :checksum}` |
| `§ 55 08 14 168 025 38` | `{:error, :characters}` |

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `:length` | too few or too many characters once separators are removed | `1850775123456` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.FranceNumeroDIdentificationAuRepertoire{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.FranceNumeroDIdentificationAuRepertoire{}`, or raises `PublicProjects.FranceNumeroDIdentificationAuRepertoire.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.FranceNumeroDIdentificationAuRepertoire{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.FranceNumeroDIdentificationAuRepertoire.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.FranceNumeroDIdentificationAuRepertoire` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `france-numero-d-identification-au-repertoire` for every input.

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

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
