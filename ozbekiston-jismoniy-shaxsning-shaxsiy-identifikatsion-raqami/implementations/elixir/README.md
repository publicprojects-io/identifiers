# ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-elixir

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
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
    {:ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami`.

## Quick start

```elixir
iex> alias PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami
iex> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("31234567890123")
:ok
iex> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.valid?("31234567890123")
true
iex> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("§1234567890123")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami
iex> typed = "31234567890123"
iex> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(typed)
:ok
iex> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("§1234567890123"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami
iex> {:ok, id} = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("31234567890123")
iex> to_string(id)
"31234567890123"
iex> byte_size(to_string(id))
14
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami
iex> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact("31234567890123")
"31234567890123"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami
iex> Enum.split_with(["31234567890123", "§1234567890123", ""], &OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.valid?/1)
{["31234567890123"], ["§1234567890123", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami
iex> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("§1234567890123")
{:error, :characters}
iex> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse!("§1234567890123")
** (PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `31234567890123` | `:ok` |
| `3123456789012` | `{:error, :length}` |
| `01234567890123` | `{:error, :structure}` |
| `§1234567890123` | `{:error, :characters}` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `:length` | too few or too many characters once separators are removed | `3123456789012` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami{}`, or raises `PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` for every input.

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

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
