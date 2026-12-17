# ukrayina-rnokpp-with-elixir

Validate the **Taxpayer Registration Card Number (RNOKPP)** of **Ukraine** — Реєстраційний номер облікової картки платника податків (РНОКПП) (Україна (Ukrayina)) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`ukrayina-rnokpp`](https://github.com/publicprojects-io/ukrayina-rnokpp/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

**Where to find it:** Printed on the Taxpayer Registration Card (Картка платника податків) and required for employment, banking, and Ukraine's mandatory state social (including health) insurance records.

| | |
|---|---|
| Country | Ukraine (Україна (Ukrayina)), ISO 3166 code `UA` |
| Identifier | Taxpayer Registration Card Number (RNOKPP) |
| Native name | Реєстраційний номер облікової картки платника податків (РНОКПП) |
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
    {:ukrayina_rnokpp, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.UkrayinaRnokpp`.

## Quick start

```elixir
iex> alias PublicProjects.UkrayinaRnokpp
iex> UkrayinaRnokpp.validate("3006321856")
:ok
iex> UkrayinaRnokpp.valid?("3006321856")
true
iex> UkrayinaRnokpp.validate("§006321856")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.UkrayinaRnokpp
iex> typed = "3006321856"
iex> UkrayinaRnokpp.validate(typed)
:ok
iex> UkrayinaRnokpp.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.UkrayinaRnokpp
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(UkrayinaRnokpp.validate("§006321856"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.UkrayinaRnokpp
iex> {:ok, id} = UkrayinaRnokpp.parse("3006321856")
iex> to_string(id)
"3006321856"
iex> byte_size(to_string(id))
10
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.UkrayinaRnokpp
iex> UkrayinaRnokpp.compact("3006321856")
"3006321856"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.UkrayinaRnokpp
iex> Enum.split_with(["3006321856", "§006321856", ""], &UkrayinaRnokpp.valid?/1)
{["3006321856"], ["§006321856", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.UkrayinaRnokpp
iex> UkrayinaRnokpp.parse("§006321856")
{:error, :characters}
iex> UkrayinaRnokpp.parse!("§006321856")
** (PublicProjects.UkrayinaRnokpp.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3006321856` | `:ok` |
| `300632185` | `{:error, :length}` |
| `0006321856` | `{:error, :checksum}` |
| `§006321856` | `{:error, :characters}` |

## Format

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

## Validation rules

Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§006321856` |
| `:length` | too few or too many characters once separators are removed | `300632185` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0006321856` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.UkrayinaRnokpp{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.UkrayinaRnokpp{}`, or raises `PublicProjects.UkrayinaRnokpp.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.UkrayinaRnokpp{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.UkrayinaRnokpp.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.UkrayinaRnokpp` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `ukrayina-rnokpp` for every input.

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

- [Taxpayer Identification Number#Ukraine](https://en.wikipedia.org/wiki/Taxpayer_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-input` and `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
