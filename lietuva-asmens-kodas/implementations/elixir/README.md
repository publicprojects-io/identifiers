# lietuva-asmens-kodas-with-elixir

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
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
    {:lietuva_asmens_kodas, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.LietuvaAsmensKodas`.

## Quick start

```elixir
iex> alias PublicProjects.LietuvaAsmensKodas
iex> LietuvaAsmensKodas.validate("33309240064")
:ok
iex> LietuvaAsmensKodas.valid?("33309240064")
true
iex> LietuvaAsmensKodas.validate("§3309240064")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.LietuvaAsmensKodas
iex> typed = "33309240064"
iex> LietuvaAsmensKodas.validate(typed)
:ok
iex> LietuvaAsmensKodas.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.LietuvaAsmensKodas
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(LietuvaAsmensKodas.validate("§3309240064"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.LietuvaAsmensKodas
iex> {:ok, id} = LietuvaAsmensKodas.parse("33309240064")
iex> to_string(id)
"33309240064"
iex> byte_size(to_string(id))
11
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.LietuvaAsmensKodas
iex> LietuvaAsmensKodas.compact("33309240064")
"33309240064"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.LietuvaAsmensKodas
iex> Enum.split_with(["33309240064", "§3309240064", ""], &LietuvaAsmensKodas.valid?/1)
{["33309240064"], ["§3309240064", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.LietuvaAsmensKodas
iex> LietuvaAsmensKodas.parse("§3309240064")
{:error, :characters}
iex> LietuvaAsmensKodas.parse!("§3309240064")
** (PublicProjects.LietuvaAsmensKodas.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `33309240064` | `:ok` |
| `39001010841` | `:ok` |
| `39001010590` | `:ok` |
| `3900101000` | `{:error, :length}` |
| `3900101000x` | `{:error, :characters}` |
| `03309240064` | `{:error, :structure}` |
| `33319240064` | `{:error, :date}` |
| `13309240064` | `{:error, :checksum}` |
| `§3309240064` | `{:error, :characters}` |

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Validation rules

Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3900101000x` |
| `:length` | too few or too many characters once separators are removed | `3900101000` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `03309240064` |
| `:date` | the embedded date of birth is not a real calendar date | `33319240064` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `13309240064` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.LietuvaAsmensKodas{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.LietuvaAsmensKodas{}`, or raises `PublicProjects.LietuvaAsmensKodas.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.LietuvaAsmensKodas{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.LietuvaAsmensKodas.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.LietuvaAsmensKodas` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `lietuva-asmens-kodas` for every input.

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

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- [Specification](spec/index.md)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
