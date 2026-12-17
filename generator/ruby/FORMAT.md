# Ruby validator definitions

`<crate>/defs/ruby.rb` are the Ruby twins of `<crate>/defs/rust.rs` (and of
`<crate>/defs/python.py`, the closest existing port): one section per Rust section, same
order, same header, written with Ruby comments: `# ==== name`. `generate_ruby.py` takes each
gem's names, documentation, example, compaction note and worked examples from the **Rust** def,
so the languages cannot drift; from the Ruby def it takes only the code and the extra tests. The
section's code is pasted, indented by six spaces, after `private` inside `class << self` of the
gem's module `PublicProjects::<Ty>` in `lib/publicprojects/<lib>.rb`, so every method is a
private singleton method of the module and calls the others without a receiver. The def files
are not loadable Ruby (each section redefines `validate_compact`).

## Section shape

```ruby
# ==== nhs-number
def validate_compact(s)
  # Only digits are allowed (else Characters), and exactly ten of them (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  d = digits_of(s)
  # Weights 10 down to 2 over the first nine digits, modulo 11.
  remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
  check = remainder.zero? ? 0 : 11 - remainder
  # A check of 10 cannot be written as one digit, so such numbers are never issued.
  return :checksum if check == 10 || check != d[9]

  nil
end
# TESTS
def test_rejects_a_wrong_check_digit
  # The last digit is one more than the check digit.
  assert_kind "9434765918", :checksum
  # A valid number.
  assert_kind "9434765919", nil
end
```

## Rules

- Only the `# ==== name` line is needed as a header; `# TESTS` separates the tests. Write the
  code at column 0 with two-space indentation; keep lines within 94 columns (the generator
  indents by six).
- `def validate_compact(s)` returns `nil` when valid, otherwise `:characters`, `:length`,
  `:checksum`, `:date` or `:structure` — exactly what the Rust `validate_compact` returns for the
  same input, for **every** input including non-ASCII; it must never raise. `difftest_langs.py`
  checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets `def compact_unchecked(value)` with identical
  results. Other private helpers keep their Rust name (`baltic_check`). A Rust `pub fn`
  (`luhn_check_passes`) is written as a plain `def` of the same name with a YARD comment; the
  generator finds Rust `pub fn` names and makes those methods public (`PublicProjects::<Ty>.name`).
  Do not name a method after a public API method (`validate`, `valid?`, `compact`, `describe`),
  `utf8`, a shared helper, or a `Kernel`/`Object` method (`format`, `p`, `print`, `select`,
  `test`, `hash`, `send`, `method`, `display`, `freeze`, ...).
- Shared helpers (from `generator/ruby/helpers.rb`, copied in as needed; call them **with
  parentheses**, which is how the generator detects use): `strip_separators, is_digits,
  is_upper, is_upper_alnum, check_digits (s, *lengths; returns Symbol or nil), digits_of
  (Array<Integer>), number (saturating at the Rust u64 maximum), field (saturating at the u32
  maximum), weighted_sum (Array, Array; over as many digits as there are weights), modulo
  (String, Integer), luhn_valid, verhoeff_valid, is_calendar_date, is_month_day`. Rust
  `check_digits(s, &[9, 10])?` becomes `shape = check_digits(s, 9, 10)` then
  `return shape if shape`.
- A Rust closure becomes a lambda local (`value = ->(c) { ... }`, called `value.call(c)`) or a
  private method of its own; a Rust `const` inside a function becomes a lower-case local (a
  constant inside a method is a syntax error). Keep the code ASCII outside comments: write
  non-ASCII characters in strings as `"Ñ"`-style escapes.
- **String model.** The generated `validate`/`compact` convert the input to a valid UTF-8 String
  before calling your code, so `s` is always valid UTF-8 and regexes and `each_char` never raise.
  A Ruby String indexes characters (code points), like Python: after an ASCII check (`is_digits`,
  `is_upper_alnum`, `s.ascii_only?`, explicit ranges) `s.length` is Rust's `s.len()` and `s[i]`
  is Rust's byte `b[i]` as a one-character String. **Before** any ASCII check they differ:
  Rust `s.len()` there is `s.bytesize`; Rust `s.chars().count()` is `s.length`; Rust
  `s.as_bytes()[i]` is `s.getbyte(i)` (an Integer); Rust `s.is_ascii()` is `s.ascii_only?`.
  A Rust slice `&s[a..b]` is only ever taken where it cannot panic, which means ASCII by then;
  check that your Ruby slice `s[a...b]` is taken under the same condition. Beware: Ruby
  `s[i]` past the end is `nil`, and `s[a...b]` with `a > s.length` is `nil` (Python gives `""`);
  comparing `nil` raises, so guard exactly where Rust guards.
- **ASCII only.** Never use `[[:digit:]]`, `[[:alpha:]]`, `\p{...}`, `\w`, `to_i`, `Integer()`
  (they accept signs, underscores, spaces or other scripts), or `upcase`/`downcase`/`capitalize`
  without `:ascii` on unvalidated text: use explicit ranges (`c >= "0" && c <= "9"`,
  `/\A[0-9A-Z]+\z/`), `c.ord - 48`, and the helpers. Where Rust calls `to_ascii_uppercase`, write
  `upcase(:ascii)`; where Rust calls the Unicode `to_uppercase`/`to_lowercase`, plain
  `upcase`/`downcase` is the twin (difftest will tell). Rust `trim()` strips Unicode
  `White_Space`; Ruby `strip` strips ASCII whitespace and NUL only, so port it with an explicit
  character class. Rust `char::is_alphanumeric` and friends are Unicode: use the matching
  `\p{...}` classes and let difftest confirm (Ruby 3.1 has Unicode 13; report any mismatch that
  comes only from a newer Unicode version instead of hacking around it).
- **Integers.** Ruby Integers do not overflow; check the Rust code does not rely on wrapping.
  Ruby `%` with a positive divisor is Rust `rem_euclid`; Ruby `/` floors, Rust integer `/`
  truncates: they agree on non-negative values only. Rust `%` on a negative signed value is not
  Ruby `%`.
- `# frozen_string_literal: true` is on: build strings with `String.new`, `+""`, `map`/`join`,
  never by mutating a literal.
- The gem must be warning-free under `ruby -w`: no unused local variables (prefix with `_`), no
  ambiguous arguments (`f -1`), no useless comparisons in void context, consistent indentation.
- Carry over every explanatory `//` comment from the Rust section as a `#` comment, adapted to
  Ruby. Do not write a helper name followed by `(` inside a comment unless the helper is used.
- Ruby 3.0: no syntax newer than 3.0 (no hash shorthand `{x:}`, no anonymous block/argument
  forwarding `&`/`*`).
- Tests after `# TESTS` are minitest methods `def test_<rust_test_name>` pasted into the class
  `Test<Ty> < Minitest::Test` of `test/test_<lib>.rb`, where `ID` is the gem module
  (`ID.compact("x")`, `ID.luhn_check_passes("x")`, `ID::Identifier`, `ID::Error`) and
  `assert_kind(value, expected)` asserts `ID.validate(value)` (`nil` means valid). Port every
  Rust test in the section, with its comments: `assert_eq!(validate(x), Ok(()))` is
  `assert_kind x, nil`, `Err(E::Checksum)` is `assert_kind x, :checksum`,
  `assert_eq!(compact(x), "y")` is `assert_equal "y", ID.compact(x)`, `assert!(f(x))` is
  `assert ID.f(x)`. Use `"é"`-style escapes for non-ASCII in test strings. Do not use the
  generated names `test_example_is_valid_and_every_constructor_agrees`, `test_values_are_frozen`,
  `test_worked_examples`, `test_compact_is_idempotent`, `test_validation_is_total`,
  `test_any_encoding_is_read_as_utf8_and_never_raises`, `test_non_strings_are_programming_errors`,
  `test_errors_name_the_rule_and_never_echo_the_input`.
- Two spaces of indentation, double quotes.

## Workflow

Tools: Ruby 3.0 or later with minitest, and `gem`.

```sh
python3 -I generator/ruby/generate_ruby.py <slug-or-crate>...    # writes <crate>/implementations/ruby/
generator/ruby/check.sh $(python3 -I generator/lang_common.py ruby 1-europe.rs)
python3 -I generator/difftest_langs.py --lang ruby --work ruby-1 <slug-or-crate>...
```
