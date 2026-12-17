# polska-numer-identyfikacji-podatkowej-with-elixir

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`polska-numer-identyfikacji-podatkowej`](https://github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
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
    {:polska_numer_identyfikacji_podatkowej, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.PolskaNumerIdentyfikacjiPodatkowej`.

## Quick start

```elixir
iex> alias PublicProjects.PolskaNumerIdentyfikacjiPodatkowej
iex> PolskaNumerIdentyfikacjiPodatkowej.validate("123-456-32-18")
:ok
iex> PolskaNumerIdentyfikacjiPodatkowej.valid?("123-456-32-18")
true
iex> PolskaNumerIdentyfikacjiPodatkowej.validate("§23-456-32-18")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.PolskaNumerIdentyfikacjiPodatkowej
iex> typed = "123-456-32-18"
iex> PolskaNumerIdentyfikacjiPodatkowej.validate(typed)
:ok
iex> PolskaNumerIdentyfikacjiPodatkowej.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.PolskaNumerIdentyfikacjiPodatkowej
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(PolskaNumerIdentyfikacjiPodatkowej.validate("§23-456-32-18"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.PolskaNumerIdentyfikacjiPodatkowej
iex> {:ok, id} = PolskaNumerIdentyfikacjiPodatkowej.parse("123-456-32-18")
iex> to_string(id)
"1234563218"
iex> byte_size(to_string(id))
10
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.PolskaNumerIdentyfikacjiPodatkowej
iex> PolskaNumerIdentyfikacjiPodatkowej.compact("123-456-32-18")
"1234563218"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.PolskaNumerIdentyfikacjiPodatkowej
iex> Enum.split_with(["123-456-32-18", "§23-456-32-18", ""], &PolskaNumerIdentyfikacjiPodatkowej.valid?/1)
{["123-456-32-18"], ["§23-456-32-18", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.PolskaNumerIdentyfikacjiPodatkowej
iex> PolskaNumerIdentyfikacjiPodatkowej.parse("§23-456-32-18")
{:error, :characters}
iex> PolskaNumerIdentyfikacjiPodatkowej.parse!("§23-456-32-18")
** (PublicProjects.PolskaNumerIdentyfikacjiPodatkowej.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-456-32-18` | `:ok` |
| `526-025-02-74` | `:ok` |
| `526-025-02` | `{:error, :length}` |
| `0234563218` | `{:error, :checksum}` |
| `§23-456-32-18` | `{:error, :characters}` |

## Format

10 numeric digits used for tax identification.

## Validation rules

Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§23-456-32-18` |
| `:length` | too few or too many characters once separators are removed | `526-025-02` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0234563218` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.PolskaNumerIdentyfikacjiPodatkowej{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.PolskaNumerIdentyfikacjiPodatkowej{}`, or raises `PublicProjects.PolskaNumerIdentyfikacjiPodatkowej.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.PolskaNumerIdentyfikacjiPodatkowej{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.PolskaNumerIdentyfikacjiPodatkowej.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.PolskaNumerIdentyfikacjiPodatkowej` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `polska-numer-identyfikacji-podatkowej` for every input.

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

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- [Specification](spec/index.md)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
