# Elixir validator definitions

`<crate>/defs/elixir.ex` are the Elixir twins of `<crate>/defs/rust.rs` (and of the Go,
Java, C# and TypeScript defs): one section per Rust section, same order, same header written as
an Elixir comment, `# ==== name`. `generate_elixir.py` takes each module's names,
documentation, example, compaction note and worked examples from the **Rust** def, so the
languages cannot drift; from the Elixir def it takes only the code and the extra tests. The
section's code is pasted inside `defmodule PublicProjects.<Ty>` after the public API, and
`mix format` runs on the output. The def files are not compiled on their own.

## Section shape

```elixir
# ==== nhs-number
defp validate_compact(s) do
  # Only digits are allowed (else Characters), and exactly ten of them (else Length).
  with :ok <- check_digits(s, [10]) do
    d = digits_of(s)
    # Weights 10 down to 2 over the first nine digits, modulo 11.
    remainder = rem(weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]), 11)
    check = if remainder == 0, do: 0, else: 11 - remainder
    # A check of 10 cannot be written as one digit, so such numbers are never issued.
    if check == 10 or check != Enum.at(d, 9), do: {:error, :checksum}, else: :ok
  end
end
# TESTS
test "rejects a wrong check digit" do
  # The last digit is one more than the check digit.
  expect("9434765918", :checksum)
  # A valid number.
  expect("9434765919", :ok)
end
```

## Rules

- Only the `# ==== name` line is needed as a header; `# TESTS` (alone on its line) starts the
  tests.
- `defp validate_compact(s)` returns `:ok` when valid, otherwise `{:error, kind}` with kind
  `:characters`, `:length`, `:checksum`, `:date` or `:structure` — exactly what the Rust
  `validate_compact` returns for the same input, for **every** input including non-ASCII; it
  must never raise, for any binary (even invalid UTF-8). `difftest_langs.py` checks this on
  ~500,000 inputs.
- A Rust `?` early return becomes `with :ok <- step(...) do ... end` (a `with` without `else`
  passes the `{:error, kind}` through); other early returns become `cond`, `if`/`else` or
  small private functions. Keep the Rust order of checks exactly.
- A Rust section that defines `fn compact` gets `defp compact_unchecked(value)` with identical
  results (the generator otherwise adds one that calls `strip_separators`). Other private
  helpers keep their Rust name as `defp` (`baltic_check`). A Rust `pub fn`
  (`luhn_check_passes`) becomes `def luhn_check_passes(value) when is_binary(value)` with an
  `@doc ~S"""..."""` whose example is an `iex>` doctest (it runs in the tests).
- Every `defp` you write must be used, or compilation fails (`--warnings-as-errors`): no
  unused variables either (prefix with `_`).
- Shared helpers (from `generator/elixir/helpers.ex`, copied in as needed, same names as the
  Rust): `strip_separators, is_digits, is_upper, is_upper_alnum, check_digits(s, lengths_list)
  (:ok | {:error, :characters | :length}), digits_of (a list of integers; index with
  Enum.at), number (saturates at 2^64-1), field (saturates at 2^32-1), weighted_sum(list,
  list), modulo(string, n), luhn_valid, verhoeff_valid, is_calendar_date(y, m, d),
  is_month_day(m, d)`. Do not redefine them in a section.
- Elixir strings are UTF-8 binaries, the same bytes as Rust's `&str`: port with byte
  semantics. `s.len()` is `byte_size(s)`; `s.as_bytes()[i]` is `:binary.at(s, i)`;
  `&s[a..b]` is `binary_part(s, a, b - a)`; `&s[a..]` is
  `binary_part(s, a, byte_size(s) - a)`; `s.bytes()` is `:binary.bin_to_list(s)` or
  `for <<b <- s>>`; binary pattern matching (`<<a, b, rest::binary>>`) is welcome.
  `s.chars().count()` is `length(String.codepoints(s))` — **not** `String.length/1`, which
  counts graphemes. `s.chars()` is `String.codepoints(s)` (each a binary) or
  `for <<c::utf8 <- s>>` (code points). Rust `to_ascii_uppercase` is
  `String.upcase(s, :ascii)` (bytes outside a-z untouched). `starts_with` is
  `String.starts_with?`; `contains` on a slice is `in`.
- Arithmetic: Rust `/` on integers is `div`, `%` on unsigned values is `rem`, `rem_euclid` is
  `Integer.mod`, `is_multiple_of(n)` is `rem(x, n) == 0`. Elixir integers do not overflow:
  where the Rust relies on saturation or wrapping (`saturating_*`, `wrapping_sub`, `checked_*`),
  reproduce it explicitly. Character tests are ASCII only: `b in ?0..?9`, `b in ?A..?Z`.
- Use `?A`-style character literals, never `//` (the range step operator) in validator code,
  and do not write a helper name followed by `(` inside a comment (the generator would copy
  that helper in, and an unused helper fails compilation).
- Carry over every explanatory `//` comment from the Rust section as a `#` comment.
- Tests after `# TESTS` are ExUnit `test "..." do ... end` blocks pasted into the generated
  `test/<lib>_test.exs`, which has `import PublicProjects.<Ty>` (so `validate`, `compact`,
  `parse`, `luhn_check_passes` are callable unqualified) and provides `expect(value, kind)`
  (`:ok` means valid). Port every Rust test in the section, with its comments: name each after
  the Rust test with spaces for underscores (`fn luhn_is_advisory` -> `test "luhn is
  advisory"`). `assert_eq!(validate(x), Err(E::K))` -> `expect(x, :k)`; `assert_eq!(compact(x),
  y)` -> `assert compact(x) == y`; `assert!(!f(x))` -> `refute f(x)`. Do not reuse the generated
  names `example is valid and every constructor agrees`, `worked examples`, `compact is
  idempotent`, `validation is total`, `a non-binary argument is a FunctionClauseError`, `errors
  name the rule and never echo the input`.

## Workflow

```sh
python3 -I generator/elixir/generate_elixir.py <slug-or-crate>...   # writes <crate>/implementations/elixir/
generator/elixir/check.sh $(python3 -I generator/lang_common.py elixir 1-europe.rs)
python3 -I generator/difftest_langs.py --lang elixir --work elixir-1 <slug-or-crate>...
```
