# qatar-al-raqm-al-shakhsi-with-elixir

Validate the **Qatar ID Number (QID)** of **Qatar** — الرقم الشخصي (al-Raqm al-Shakhṣī) (قطر (Qaṭar)) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`qatar-al-raqm-al-shakhsi`](https://github.com/publicprojects-io/qatar-al-raqm-al-shakhsi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

**Where to find it:** Printed on the Qatar ID card for citizens and residents, and shown in the Metrash app.

| | |
|---|---|
| Country | Qatar (قطر (Qaṭar)), ISO 3166 code `QA` |
| Identifier | Qatar ID Number (QID) |
| Native name | الرقم الشخصي (al-Raqm al-Shakhṣī) |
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
    {:qatar_al_raqm_al_shakhsi, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.QatarAlRaqmAlShakhsi`.

## Quick start

```elixir
iex> alias PublicProjects.QatarAlRaqmAlShakhsi
iex> QatarAlRaqmAlShakhsi.validate("28563412345")
:ok
iex> QatarAlRaqmAlShakhsi.valid?("28563412345")
true
iex> QatarAlRaqmAlShakhsi.validate("§8563412345")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.QatarAlRaqmAlShakhsi
iex> typed = "28563412345"
iex> QatarAlRaqmAlShakhsi.validate(typed)
:ok
iex> QatarAlRaqmAlShakhsi.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.QatarAlRaqmAlShakhsi
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(QatarAlRaqmAlShakhsi.validate("§8563412345"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.QatarAlRaqmAlShakhsi
iex> {:ok, id} = QatarAlRaqmAlShakhsi.parse("28563412345")
iex> to_string(id)
"28563412345"
iex> byte_size(to_string(id))
11
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.QatarAlRaqmAlShakhsi
iex> QatarAlRaqmAlShakhsi.compact("28563412345")
"28563412345"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.QatarAlRaqmAlShakhsi
iex> Enum.split_with(["28563412345", "§8563412345", ""], &QatarAlRaqmAlShakhsi.valid?/1)
{["28563412345"], ["§8563412345", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.QatarAlRaqmAlShakhsi
iex> QatarAlRaqmAlShakhsi.parse("§8563412345")
{:error, :characters}
iex> QatarAlRaqmAlShakhsi.parse!("§8563412345")
** (PublicProjects.QatarAlRaqmAlShakhsi.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `28563412345` | `:ok` |
| `2856341234` | `{:error, :length}` |
| `18563412345` | `{:error, :structure}` |
| `§8563412345` | `{:error, :characters}` |

## Format

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

## Validation rules

Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§8563412345` |
| `:length` | too few or too many characters once separators are removed | `2856341234` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `18563412345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.QatarAlRaqmAlShakhsi{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.QatarAlRaqmAlShakhsi{}`, or raises `PublicProjects.QatarAlRaqmAlShakhsi.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.QatarAlRaqmAlShakhsi{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.QatarAlRaqmAlShakhsi.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.QatarAlRaqmAlShakhsi` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `qatar-al-raqm-al-shakhsi` for every input.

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
- Lily Design System `qatar-al-raqm-al-shakhsi-input` and `qatar-al-raqm-al-shakhsi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
