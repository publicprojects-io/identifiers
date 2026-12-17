# eire-individual-health-identifier-with-elixir

Validate the **Individual Health Identifier (IHI)** of **Eire** — Individual Health Identifier (IHI) (Éire / Eire) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`eire-individual-health-identifier`](https://github.com/publicprojects-io/eire-individual-health-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

**Where to find it:** HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

| | |
|---|---|
| Country | Eire (Éire / Eire), ISO 3166 code `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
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
    {:eire_individual_health_identifier, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.EireIndividualHealthIdentifier`.

## Quick start

```elixir
iex> alias PublicProjects.EireIndividualHealthIdentifier
iex> EireIndividualHealthIdentifier.validate("1234567890")
:ok
iex> EireIndividualHealthIdentifier.valid?("1234567890")
true
iex> EireIndividualHealthIdentifier.validate("§234567890")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.EireIndividualHealthIdentifier
iex> typed = "1234567890"
iex> EireIndividualHealthIdentifier.validate(typed)
:ok
iex> EireIndividualHealthIdentifier.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.EireIndividualHealthIdentifier
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(EireIndividualHealthIdentifier.validate("§234567890"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.EireIndividualHealthIdentifier
iex> {:ok, id} = EireIndividualHealthIdentifier.parse("1234567890")
iex> to_string(id)
"1234567890"
iex> byte_size(to_string(id))
10
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.EireIndividualHealthIdentifier
iex> EireIndividualHealthIdentifier.compact("1234567890")
"1234567890"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.EireIndividualHealthIdentifier
iex> Enum.split_with(["1234567890", "§234567890", ""], &EireIndividualHealthIdentifier.valid?/1)
{["1234567890"], ["§234567890", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.EireIndividualHealthIdentifier
iex> EireIndividualHealthIdentifier.parse("§234567890")
{:error, :characters}
iex> EireIndividualHealthIdentifier.parse!("§234567890")
** (PublicProjects.EireIndividualHealthIdentifier.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234567890` | `:ok` |
| `123456789` | `{:error, :length}` |
| `§234567890` | `{:error, :characters}` |

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Validation rules

Ten digits. The Health Service Executive does not publish a check algorithm.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234567890` |
| `:length` | too few or too many characters once separators are removed | `123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.EireIndividualHealthIdentifier{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.EireIndividualHealthIdentifier{}`, or raises `PublicProjects.EireIndividualHealthIdentifier.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.EireIndividualHealthIdentifier{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.EireIndividualHealthIdentifier.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.EireIndividualHealthIdentifier` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `eire-individual-health-identifier` for every input.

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

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- [Specification](spec/index.md)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
