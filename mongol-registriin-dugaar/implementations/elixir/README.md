# mongol-registriin-dugaar-with-elixir

Validate the **Civil Registration Number** of **Mongolia** — Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Where to find it:** Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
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
    {:mongol_registriin_dugaar, "~> 0.1.1"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.MongolRegistriinDugaar`.

## Quick start

```elixir
iex> alias PublicProjects.MongolRegistriinDugaar
iex> MongolRegistriinDugaar.validate("УБ90010112")
:ok
iex> MongolRegistriinDugaar.valid?("УБ90010112")
true
iex> MongolRegistriinDugaar.validate("§Б90010112")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.MongolRegistriinDugaar
iex> typed = "УБ90010112"
iex> MongolRegistriinDugaar.validate(typed)
:ok
iex> MongolRegistriinDugaar.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.MongolRegistriinDugaar
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(MongolRegistriinDugaar.validate("§Б90010112"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.MongolRegistriinDugaar
iex> {:ok, id} = MongolRegistriinDugaar.parse("УБ90010112")
iex> to_string(id)
"УБ90010112"
iex> byte_size(to_string(id))
12
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.MongolRegistriinDugaar
iex> MongolRegistriinDugaar.compact("УБ90010112")
"УБ90010112"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.MongolRegistriinDugaar
iex> Enum.split_with(["УБ90010112", "§Б90010112", ""], &MongolRegistriinDugaar.valid?/1)
{["УБ90010112"], ["§Б90010112", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.MongolRegistriinDugaar
iex> MongolRegistriinDugaar.parse("§Б90010112")
{:error, :characters}
iex> MongolRegistriinDugaar.parse!("§Б90010112")
** (PublicProjects.MongolRegistriinDugaar.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `УБ90010112` | `:ok` |
| `УБ9001011` | `{:error, :length}` |
| `У190010112` | `{:error, :structure}` |
| `УБ90130112` | `{:error, :date}` |
| `ӨҮ02270934` | `:ok` |
| `уб90010112` | `{:error, :characters}` |
| `UB90010112` | `{:error, :characters}` |
| `§Б90010112` | `{:error, :characters}` |

## Format

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

## Validation rules

Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `уб90010112` |
| `:length` | too few or too many characters once separators are removed | `УБ9001011` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `У190010112` |
| `:date` | the embedded date of birth is not a real calendar date | `УБ90130112` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.MongolRegistriinDugaar{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.MongolRegistriinDugaar{}`, or raises `PublicProjects.MongolRegistriinDugaar.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.MongolRegistriinDugaar{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.MongolRegistriinDugaar.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.MongolRegistriinDugaar` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `mongol-registriin-dugaar` for every input.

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
- Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
