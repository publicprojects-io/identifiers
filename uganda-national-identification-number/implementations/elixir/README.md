# uganda-national-identification-number-with-elixir

Validate the **National Identification Number (NIN)** of **Uganda** in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`uganda-national-identification-number`](https://github.com/publicprojects-io/uganda-national-identification-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

**Where to find it:** Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

| | |
|---|---|
| Country | Uganda, ISO 3166 code `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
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
    {:uganda_national_identification_number, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.UgandaNationalIdentificationNumber`.

## Quick start

```elixir
iex> alias PublicProjects.UgandaNationalIdentificationNumber
iex> UgandaNationalIdentificationNumber.validate("CM90123456ABCD")
:ok
iex> UgandaNationalIdentificationNumber.valid?("CM90123456ABCD")
true
iex> UgandaNationalIdentificationNumber.validate("§M90123456ABCD")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.UgandaNationalIdentificationNumber
iex> typed = "CM90123456ABCD"
iex> UgandaNationalIdentificationNumber.validate(typed)
:ok
iex> UgandaNationalIdentificationNumber.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.UgandaNationalIdentificationNumber
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(UgandaNationalIdentificationNumber.validate("§M90123456ABCD"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.UgandaNationalIdentificationNumber
iex> {:ok, id} = UgandaNationalIdentificationNumber.parse("CM90123456ABCD")
iex> to_string(id)
"CM90123456ABCD"
iex> byte_size(to_string(id))
14
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.UgandaNationalIdentificationNumber
iex> UgandaNationalIdentificationNumber.compact("CM90123456ABCD")
"CM90123456ABCD"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.UgandaNationalIdentificationNumber
iex> Enum.split_with(["CM90123456ABCD", "§M90123456ABCD", ""], &UgandaNationalIdentificationNumber.valid?/1)
{["CM90123456ABCD"], ["§M90123456ABCD", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.UgandaNationalIdentificationNumber
iex> UgandaNationalIdentificationNumber.parse("§M90123456ABCD")
{:error, :characters}
iex> UgandaNationalIdentificationNumber.parse!("§M90123456ABCD")
** (PublicProjects.UgandaNationalIdentificationNumber.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `CM90123456ABCD` | `:ok` |
| `CM90123456ABC` | `{:error, :length}` |
| `C190123456ABCD` | `{:error, :structure}` |
| `CM9012345AABCD` | `{:error, :structure}` |
| `CF85012345678X` | `:ok` |
| `§M90123456ABCD` | `{:error, :characters}` |

## Format

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

## Validation rules

Fourteen characters issued by the National Identification and Registration Authority: two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§M90123456ABCD` |
| `:length` | too few or too many characters once separators are removed | `CM90123456ABC` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `C190123456ABCD` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.UgandaNationalIdentificationNumber{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.UgandaNationalIdentificationNumber{}`, or raises `PublicProjects.UgandaNationalIdentificationNumber.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.UgandaNationalIdentificationNumber{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.UgandaNationalIdentificationNumber.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.UgandaNationalIdentificationNumber` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `uganda-national-identification-number` for every input.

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
- Lily Design System `uganda-national-identification-number-input` and `uganda-national-identification-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
