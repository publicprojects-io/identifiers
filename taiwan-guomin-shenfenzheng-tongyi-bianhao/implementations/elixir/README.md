# taiwan-guomin-shenfenzheng-tongyi-bianhao-with-elixir

Validate the **National Identification Card Number** of **Taiwan** — 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/rust): same rules, same results.

## Introduction

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

**Where to find it:** Printed on the National Identification Card (國民身分證) and used for National Health Insurance, banking, tax filing and household registration.

| | |
|---|---|
| Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
| Identifier | National Identification Card Number |
| Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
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
    {:taiwan_guomin_shenfenzheng_tongyi_bianhao, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao`.

## Quick start

```elixir
iex> alias PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao
iex> TaiwanGuominShenfenzhengTongyiBianhao.validate("A123456789")
:ok
iex> TaiwanGuominShenfenzhengTongyiBianhao.valid?("A123456789")
true
iex> TaiwanGuominShenfenzhengTongyiBianhao.validate("§123456789")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao
iex> typed = "A123456789"
iex> TaiwanGuominShenfenzhengTongyiBianhao.validate(typed)
:ok
iex> TaiwanGuominShenfenzhengTongyiBianhao.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(TaiwanGuominShenfenzhengTongyiBianhao.validate("§123456789"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao
iex> {:ok, id} = TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789")
iex> to_string(id)
"A123456789"
iex> byte_size(to_string(id))
10
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao
iex> TaiwanGuominShenfenzhengTongyiBianhao.compact("A123456789")
"A123456789"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao
iex> Enum.split_with(["A123456789", "§123456789", ""], &TaiwanGuominShenfenzhengTongyiBianhao.valid?/1)
{["A123456789"], ["§123456789", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao
iex> TaiwanGuominShenfenzhengTongyiBianhao.parse("§123456789")
{:error, :characters}
iex> TaiwanGuominShenfenzhengTongyiBianhao.parse!("§123456789")
** (PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456789` | `:ok` |
| `A12345678` | `{:error, :length}` |
| `0123456789` | `{:error, :structure}` |
| `B123456789` | `{:error, :checksum}` |
| `§123456789` | `{:error, :characters}` |

## Format

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

## Validation rules

A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456789` |
| `:length` | too few or too many characters once separators are removed | `A12345678` |
| `:structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456789` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `B123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao{}`, or raises `PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao` for every input.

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

- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
- [Specification](spec/index.md)
- Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
