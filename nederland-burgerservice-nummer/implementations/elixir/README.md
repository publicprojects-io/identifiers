# nederland-burgerservice-nummer-with-elixir

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`nederland-burgerservice-nummer`](https://github.com/publicprojects-io/nederland-burgerservice-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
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
    {:nederland_burgerservice_nummer, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.NederlandBurgerserviceNummer`.

## Quick start

```elixir
iex> alias PublicProjects.NederlandBurgerserviceNummer
iex> NederlandBurgerserviceNummer.validate("111222333")
:ok
iex> NederlandBurgerserviceNummer.valid?("111222333")
true
iex> NederlandBurgerserviceNummer.validate("§11222333")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.NederlandBurgerserviceNummer
iex> typed = "111222333"
iex> NederlandBurgerserviceNummer.validate(typed)
:ok
iex> NederlandBurgerserviceNummer.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.NederlandBurgerserviceNummer
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(NederlandBurgerserviceNummer.validate("§11222333"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.NederlandBurgerserviceNummer
iex> {:ok, id} = NederlandBurgerserviceNummer.parse("111222333")
iex> to_string(id)
"111222333"
iex> byte_size(to_string(id))
9
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.NederlandBurgerserviceNummer
iex> NederlandBurgerserviceNummer.compact("111222333")
"111222333"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.NederlandBurgerserviceNummer
iex> Enum.split_with(["111222333", "§11222333", ""], &NederlandBurgerserviceNummer.valid?/1)
{["111222333"], ["§11222333", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.NederlandBurgerserviceNummer
iex> NederlandBurgerserviceNummer.parse("§11222333")
{:error, :characters}
iex> NederlandBurgerserviceNummer.parse!("§11222333")
** (PublicProjects.NederlandBurgerserviceNummer.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111222333` | `:ok` |
| `111222334` | `{:error, :checksum}` |
| `000000000` | `{:error, :checksum}` |
| `11122233` | `{:error, :length}` |
| `11122233a` | `{:error, :characters}` |
| `§11222333` | `{:error, :characters}` |

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Validation rules

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11122233a` |
| `:length` | too few or too many characters once separators are removed | `11122233` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `111222334` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.NederlandBurgerserviceNummer{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.NederlandBurgerserviceNummer{}`, or raises `PublicProjects.NederlandBurgerserviceNummer.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.NederlandBurgerserviceNummer{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.NederlandBurgerserviceNummer.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.NederlandBurgerserviceNummer` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `nederland-burgerservice-nummer` for every input.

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

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- [Specification](spec/index.md)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
