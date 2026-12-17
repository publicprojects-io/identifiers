# luxembourg-matricule-with-elixir

Validate the **National Identification Number (Matricule)** of **Luxembourg** — Numéro d'Identification Nationale (Matricule) (Luxembourg) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`luxembourg-matricule`](https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

| | |
|---|---|
| Country | Luxembourg, ISO 3166 code `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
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
    {:luxembourg_matricule, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.LuxembourgMatricule`.

## Quick start

```elixir
iex> alias PublicProjects.LuxembourgMatricule
iex> LuxembourgMatricule.validate("1893 1201 05732")
:ok
iex> LuxembourgMatricule.valid?("1893 1201 05732")
true
iex> LuxembourgMatricule.validate("§893 1201 05732")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.LuxembourgMatricule
iex> typed = "1893 1201 05732"
iex> LuxembourgMatricule.validate(typed)
:ok
iex> LuxembourgMatricule.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.LuxembourgMatricule
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(LuxembourgMatricule.validate("§893 1201 05732"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.LuxembourgMatricule
iex> {:ok, id} = LuxembourgMatricule.parse("1893 1201 05732")
iex> to_string(id)
"1893120105732"
iex> byte_size(to_string(id))
13
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.LuxembourgMatricule
iex> LuxembourgMatricule.compact("1893 1201 05732")
"1893120105732"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.LuxembourgMatricule
iex> Enum.split_with(["1893 1201 05732", "§893 1201 05732", ""], &LuxembourgMatricule.valid?/1)
{["1893 1201 05732"], ["§893 1201 05732", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.LuxembourgMatricule
iex> LuxembourgMatricule.parse("§893 1201 05732")
{:error, :characters}
iex> LuxembourgMatricule.parse!("§893 1201 05732")
** (PublicProjects.LuxembourgMatricule.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1893 1201 05732` | `:ok` |
| `1893120105742` | `{:error, :checksum}` |
| `1893120105733` | `{:error, :checksum}` |
| `1893130105732` | `{:error, :date}` |
| `189312010573` | `{:error, :length}` |
| `§893 1201 05732` | `{:error, :characters}` |

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Validation rules

Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§893 1201 05732` |
| `:length` | too few or too many characters once separators are removed | `189312010573` |
| `:date` | the embedded date of birth is not a real calendar date | `1893130105732` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1893120105742` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.LuxembourgMatricule{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.LuxembourgMatricule{}`, or raises `PublicProjects.LuxembourgMatricule.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.LuxembourgMatricule{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.LuxembourgMatricule.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.LuxembourgMatricule` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `luxembourg-matricule` for every input.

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

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- [Specification](spec/index.md)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
