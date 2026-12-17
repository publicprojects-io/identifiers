# united-states-social-security-number-with-elixir

Validate the **Social Security Number (SSN)** of **United States** in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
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
    {:united_states_social_security_number, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.UnitedStatesSocialSecurityNumber`.

## Quick start

```elixir
iex> alias PublicProjects.UnitedStatesSocialSecurityNumber
iex> UnitedStatesSocialSecurityNumber.validate("123-45-6789")
:ok
iex> UnitedStatesSocialSecurityNumber.valid?("123-45-6789")
true
iex> UnitedStatesSocialSecurityNumber.validate("§23-45-6789")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.UnitedStatesSocialSecurityNumber
iex> typed = "123-45-6789"
iex> UnitedStatesSocialSecurityNumber.validate(typed)
:ok
iex> UnitedStatesSocialSecurityNumber.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.UnitedStatesSocialSecurityNumber
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(UnitedStatesSocialSecurityNumber.validate("§23-45-6789"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.UnitedStatesSocialSecurityNumber
iex> {:ok, id} = UnitedStatesSocialSecurityNumber.parse("123-45-6789")
iex> to_string(id)
"123456789"
iex> byte_size(to_string(id))
9
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.UnitedStatesSocialSecurityNumber
iex> UnitedStatesSocialSecurityNumber.compact("123-45-6789")
"123456789"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.UnitedStatesSocialSecurityNumber
iex> Enum.split_with(["123-45-6789", "§23-45-6789", ""], &UnitedStatesSocialSecurityNumber.valid?/1)
{["123-45-6789"], ["§23-45-6789", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.UnitedStatesSocialSecurityNumber
iex> UnitedStatesSocialSecurityNumber.parse("§23-45-6789")
{:error, :characters}
iex> UnitedStatesSocialSecurityNumber.parse!("§23-45-6789")
** (PublicProjects.UnitedStatesSocialSecurityNumber.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-45-6789` | `:ok` |
| `899-99-9999` | `:ok` |
| `000-12-3456` | `{:error, :structure}` |
| `666-12-3456` | `{:error, :structure}` |
| `900-12-3456` | `{:error, :structure}` |
| `123-00-6789` | `{:error, :structure}` |
| `123-45-0000` | `{:error, :structure}` |
| `123-45-678` | `{:error, :length}` |
| `123-45-678x` | `{:error, :characters}` |
| `000-45-6789` | `{:error, :structure}` |
| `666-45-6789` | `{:error, :structure}` |
| `900-45-6789` | `{:error, :structure}` |
| `§23-45-6789` | `{:error, :characters}` |

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `:length` | too few or too many characters once separators are removed | `123-45-678` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.UnitedStatesSocialSecurityNumber{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.UnitedStatesSocialSecurityNumber{}`, or raises `PublicProjects.UnitedStatesSocialSecurityNumber.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.UnitedStatesSocialSecurityNumber{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.UnitedStatesSocialSecurityNumber.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.UnitedStatesSocialSecurityNumber` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `united-states-social-security-number` for every input.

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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
