# bharat-ayushman-bharat-health-account-number-with-elixir

Validate the **Ayushman Bharat Health Account (ABHA) Number** of **India** — आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) (भारत (Bhārat)) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`bharat-ayushman-bharat-health-account-number`](https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

**Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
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
    {:bharat_ayushman_bharat_health_account_number, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.BharatAyushmanBharatHealthAccountNumber`.

## Quick start

```elixir
iex> alias PublicProjects.BharatAyushmanBharatHealthAccountNumber
iex> BharatAyushmanBharatHealthAccountNumber.validate("12-3456-7890-1234")
:ok
iex> BharatAyushmanBharatHealthAccountNumber.valid?("12-3456-7890-1234")
true
iex> BharatAyushmanBharatHealthAccountNumber.validate("§2-3456-7890-1234")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.BharatAyushmanBharatHealthAccountNumber
iex> typed = "12-3456-7890-1234"
iex> BharatAyushmanBharatHealthAccountNumber.validate(typed)
:ok
iex> BharatAyushmanBharatHealthAccountNumber.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.BharatAyushmanBharatHealthAccountNumber
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(BharatAyushmanBharatHealthAccountNumber.validate("§2-3456-7890-1234"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.BharatAyushmanBharatHealthAccountNumber
iex> {:ok, id} = BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234")
iex> to_string(id)
"12345678901234"
iex> byte_size(to_string(id))
14
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.BharatAyushmanBharatHealthAccountNumber
iex> BharatAyushmanBharatHealthAccountNumber.compact("12-3456-7890-1234")
"12345678901234"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.BharatAyushmanBharatHealthAccountNumber
iex> Enum.split_with(["12-3456-7890-1234", "§2-3456-7890-1234", ""], &BharatAyushmanBharatHealthAccountNumber.valid?/1)
{["12-3456-7890-1234"], ["§2-3456-7890-1234", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.BharatAyushmanBharatHealthAccountNumber
iex> BharatAyushmanBharatHealthAccountNumber.parse("§2-3456-7890-1234")
{:error, :characters}
iex> BharatAyushmanBharatHealthAccountNumber.parse!("§2-3456-7890-1234")
** (PublicProjects.BharatAyushmanBharatHealthAccountNumber.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `:ok` |
| `1234567890123` | `{:error, :length}` |
| `§2-3456-7890-1234` | `{:error, :characters}` |

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Validation rules

Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2-3456-7890-1234` |
| `:length` | too few or too many characters once separators are removed | `1234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.BharatAyushmanBharatHealthAccountNumber{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.BharatAyushmanBharatHealthAccountNumber{}`, or raises `PublicProjects.BharatAyushmanBharatHealthAccountNumber.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.BharatAyushmanBharatHealthAccountNumber{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.BharatAyushmanBharatHealthAccountNumber.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.BharatAyushmanBharatHealthAccountNumber` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `bharat-ayushman-bharat-health-account-number` for every input.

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

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- [Specification](spec/index.md)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
