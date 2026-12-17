# belgique-numero-de-registre-national-with-elixir

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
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
    {:belgique_numero_de_registre_national, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.BelgiqueNumeroDeRegistreNational`.

## Quick start

```elixir
iex> alias PublicProjects.BelgiqueNumeroDeRegistreNational
iex> BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28")
:ok
iex> BelgiqueNumeroDeRegistreNational.valid?("85.07.30-033.28")
true
iex> BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.BelgiqueNumeroDeRegistreNational
iex> typed = "85.07.30-033.28"
iex> BelgiqueNumeroDeRegistreNational.validate(typed)
:ok
iex> BelgiqueNumeroDeRegistreNational.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.BelgiqueNumeroDeRegistreNational
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.BelgiqueNumeroDeRegistreNational
iex> {:ok, id} = BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28")
iex> to_string(id)
"85073003328"
iex> byte_size(to_string(id))
11
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.BelgiqueNumeroDeRegistreNational
iex> BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28")
"85073003328"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.BelgiqueNumeroDeRegistreNational
iex> Enum.split_with(["85.07.30-033.28", "§5.07.30-033.28", ""], &BelgiqueNumeroDeRegistreNational.valid?/1)
{["85.07.30-033.28"], ["§5.07.30-033.28", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.BelgiqueNumeroDeRegistreNational
iex> BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28")
{:error, :characters}
iex> BelgiqueNumeroDeRegistreNational.parse!("§5.07.30-033.28")
** (PublicProjects.BelgiqueNumeroDeRegistreNational.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `:ok` |
| `85.07.30-033.29` | `{:error, :checksum}` |
| `85.19.30-033.28` | `{:error, :date}` |
| `85.07.32-033.28` | `{:error, :date}` |
| `85.07.30-000.28` | `{:error, :structure}` |
| `85.07.30-033.2` | `{:error, :length}` |
| `85.07.30-033.2x` | `{:error, :characters}` |
| `20.01.01-001.37` | `:ok` |
| `00.01.01-001.05` | `:ok` |
| `85.27.30-033.71` | `:ok` |
| `85.47.30-033.17` | `:ok` |
| `85.00.00-001.38` | `:ok` |
| `85.13.01-001.00` | `{:error, :date}` |
| `85.07.30-000.61` | `{:error, :structure}` |
| `§5.07.30-033.28` | `{:error, :characters}` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `:length` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `:date` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.BelgiqueNumeroDeRegistreNational{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.BelgiqueNumeroDeRegistreNational{}`, or raises `PublicProjects.BelgiqueNumeroDeRegistreNational.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.BelgiqueNumeroDeRegistreNational{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.BelgiqueNumeroDeRegistreNational.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.BelgiqueNumeroDeRegistreNational` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
