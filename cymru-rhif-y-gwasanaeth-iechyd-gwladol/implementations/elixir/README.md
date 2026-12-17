# cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-elixir

Validate the **National Health Service (NHS) Number** of **Wales** — Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) (Cymru) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`cymru-rhif-y-gwasanaeth-iechyd-gwladol`](https://github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit identifier in 3-3-4 format with a Modulus-11 check digit, shared with England and the Isle of Man and issued at birth or on first registration with a GP.

**Where to find it:** NHS Wales medical card, GP correspondence, prescriptions, hospital appointment letters, and the NHS Wales App.

| | |
|---|---|
| Country | Wales (Cymru), ISO 3166 code `GB-CYM` |
| Identifier | National Health Service (NHS) Number |
| Native name | Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) |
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
    {:cymru_rhif_y_gwasanaeth_iechyd_gwladol, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.CymruRhifYGwasanaethIechydGwladol`.

## Quick start

```elixir
iex> alias PublicProjects.CymruRhifYGwasanaethIechydGwladol
iex> CymruRhifYGwasanaethIechydGwladol.validate("943 476 5919")
:ok
iex> CymruRhifYGwasanaethIechydGwladol.valid?("943 476 5919")
true
iex> CymruRhifYGwasanaethIechydGwladol.validate("§43 476 5919")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.CymruRhifYGwasanaethIechydGwladol
iex> typed = "943 476 5919"
iex> CymruRhifYGwasanaethIechydGwladol.validate(typed)
:ok
iex> CymruRhifYGwasanaethIechydGwladol.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.CymruRhifYGwasanaethIechydGwladol
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(CymruRhifYGwasanaethIechydGwladol.validate("§43 476 5919"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.CymruRhifYGwasanaethIechydGwladol
iex> {:ok, id} = CymruRhifYGwasanaethIechydGwladol.parse("943 476 5919")
iex> to_string(id)
"9434765919"
iex> byte_size(to_string(id))
10
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.CymruRhifYGwasanaethIechydGwladol
iex> CymruRhifYGwasanaethIechydGwladol.compact("943 476 5919")
"9434765919"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.CymruRhifYGwasanaethIechydGwladol
iex> Enum.split_with(["943 476 5919", "§43 476 5919", ""], &CymruRhifYGwasanaethIechydGwladol.valid?/1)
{["943 476 5919"], ["§43 476 5919", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.CymruRhifYGwasanaethIechydGwladol
iex> CymruRhifYGwasanaethIechydGwladol.parse("§43 476 5919")
{:error, :characters}
iex> CymruRhifYGwasanaethIechydGwladol.parse!("§43 476 5919")
** (PublicProjects.CymruRhifYGwasanaethIechydGwladol.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `:ok` |
| `9434765919` | `:ok` |
| `943 476 5900` | `:ok` |
| `999 999 9999` | `:ok` |
| `943 476 5918` | `{:error, :checksum}` |
| `943 476 5960` | `{:error, :checksum}` |
| `943 476 591` | `{:error, :length}` |
| `943 476 59190` | `{:error, :length}` |
| `943 476 591X` | `{:error, :characters}` |
| (empty string) | `{:error, :characters}` |
| `9434765080` | `:ok` |
| `9434765030` | `{:error, :checksum}` |
| `9434765918` | `{:error, :checksum}` |
| `§43 476 5919` | `{:error, :characters}` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit (shared with England and the Isle of Man).

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `:length` | too few or too many characters once separators are removed | `943 476 591` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.CymruRhifYGwasanaethIechydGwladol{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.CymruRhifYGwasanaethIechydGwladol{}`, or raises `PublicProjects.CymruRhifYGwasanaethIechydGwladol.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.CymruRhifYGwasanaethIechydGwladol{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.CymruRhifYGwasanaethIechydGwladol.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.CymruRhifYGwasanaethIechydGwladol` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `cymru-rhif-y-gwasanaeth-iechyd-gwladol` for every input.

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

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- [Specification](spec/index.md)
- Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol-input` and `cymru-rhif-y-gwasanaeth-iechyd-gwladol-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
