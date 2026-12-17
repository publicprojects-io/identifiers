# kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-elixir

Validate the **Personal Identification Number (PIN)** of **Kyrgyzstan** — Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) (Кыргызстан (Kyrgyzstan)) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`kyrgyzstan-zheke-identifikatsiyalyk-nomer`](https://github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

**Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth certificates; used as the tax number on tax and social-insurance documents.

| | |
|---|---|
| Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
| Identifier | Personal Identification Number (PIN) |
| Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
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
    {:kyrgyzstan_zheke_identifikatsiyalyk_nomer, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer`.

## Quick start

```elixir
iex> alias PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer
iex> KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("21501199010012")
:ok
iex> KyrgyzstanZhekeIdentifikatsiyalykNomer.valid?("21501199010012")
true
iex> KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("§1501199010012")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer
iex> typed = "21501199010012"
iex> KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(typed)
:ok
iex> KyrgyzstanZhekeIdentifikatsiyalykNomer.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("§1501199010012"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer
iex> {:ok, id} = KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012")
iex> to_string(id)
"21501199010012"
iex> byte_size(to_string(id))
14
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer
iex> KyrgyzstanZhekeIdentifikatsiyalykNomer.compact("21501199010012")
"21501199010012"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer
iex> Enum.split_with(["21501199010012", "§1501199010012", ""], &KyrgyzstanZhekeIdentifikatsiyalykNomer.valid?/1)
{["21501199010012"], ["§1501199010012", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer
iex> KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("§1501199010012")
{:error, :characters}
iex> KyrgyzstanZhekeIdentifikatsiyalykNomer.parse!("§1501199010012")
** (PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `21501199010012` | `:ok` |
| `2150119901001` | `{:error, :length}` |
| `01501199010012` | `{:error, :structure}` |
| `23002199010012` | `{:error, :date}` |
| `12902200050011` | `:ok` |
| `§1501199010012` | `{:error, :characters}` |

## Format

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

## Validation rules

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN); a legal entity's begins with 0.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1501199010012` |
| `:length` | too few or too many characters once separators are removed | `2150119901001` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01501199010012` |
| `:date` | the embedded date of birth is not a real calendar date | `23002199010012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer{}`, or raises `PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `kyrgyzstan-zheke-identifikatsiyalyk-nomer` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer-input` and `kyrgyzstan-zheke-identifikatsiyalyk-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
