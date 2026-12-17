# Go validator definitions

`<crate>/defs/go.go` are the Go twins of `<crate>/defs/rust.rs` (and of
`<crate>/defs/typescript.ts`): one section per Rust section, same order, same `// ==== name` header.
`generate_go.py` takes each module's names, documentation, example, compaction note and worked
examples from the **Rust** def, so the languages cannot drift; from the Go def it takes only the
code and the extra tests. The section's code is pasted at package level after the public API,
and `gofmt -w` runs on the output.

## Section shape

```go
// ==== nhs-number
func validateCompact(s string) ErrorKind {
	// Only digits are allowed (else Characters), and exactly ten of them (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	d := digitsOf(s)
	// Weights 10 down to 2 over the first nine digits, modulo 11.
	remainder := weightedSum(d, []int{10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11
	check := 11 - remainder
	if remainder == 0 {
		check = 0
	}
	// A check of 10 cannot be written as one digit, so such numbers are never issued.
	if check == 10 || check != d[9] {
		return Checksum
	}
	return none
}
// TESTS
func TestRejectsAWrongCheckDigit(t *testing.T) {
	// The last digit is one more than the check digit.
	expect(t, "9434765918", Checksum)
	// A valid number.
	expect(t, "9434765919", none)
}
```

## Rules

- Only the `// ==== name` line is needed as a header.
- `func validateCompact(s string) ErrorKind` returns `none` when valid, otherwise `Characters`,
  `Length`, `Checksum`, `Date` or `Structure` — exactly what the Rust `validate_compact` returns
  for the same input, for **every** input including non-ASCII; it must never panic, even on
  invalid UTF-8.
  `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets `func compactUnchecked(value string) string` with
  identical results. Other private helpers keep their Rust meaning, in camelCase
  (`baltic_check` -> `balticCheck`). A Rust `pub fn` (`luhn_check_passes`) becomes an exported
  function (`LuhnCheckPasses`) with a doc comment starting with its name.
- Shared helpers (from `generator/go/helpers.go`, copied in as needed): `stripSeparators,
  isDigits, isUpper, isUpperAlnum, checkDigits (lengths ...int, returns ErrorKind), digitsOf
  ([]int), number (uint64, saturating), field (int, saturating at MaxInt32), weightedSum ([]int, []int), modulo (string,
  int), luhnValid, verhoeffValid, isCalendarDate, isMonthDay`.
- Go strings are UTF-8 bytes, exactly like Rust's, so the Rust code is usually the easiest
  source: `s.len()` is `len(s)`, `s.as_bytes()[i]` is `s[i]` (a byte), `&s[a..b]` is `s[a:b]`,
  `s.chars().count()` is a rune count: write `n := 0; for range s { n++ }` (the generated file
  imports nothing, so `unicode/utf8` is not available).
  Rust `rem_euclid(n)` is `((x % n) + n) % n`. `int` may be 32-bit (`GOARCH=386`, `arm`), so `number` returns `uint64`.
- The generated source file has no imports. Do not use the standard library in validator code
  (write small loops instead), so that the module stays import-free.
- Carry over every explanatory `//` comment from the Rust section. Do not write a helper name
  followed by `(` inside a comment.
- Code must pass `go vet`. Tabs for indentation (gofmt runs anyway).
- Tests after `// TESTS` are `func TestXxx(t *testing.T)` functions in the generated
  `<lib>_test.go`, which imports `encoding/json`, `errors`, `strings` and `testing` and provides
  `expect(t, value string, want ErrorKind)` (`none` means valid). Port every Rust test in the
  section, with its comments. Name functions after the Rust test names; do not use the generated
  names `TestExampleIsValidAndEveryConstructorAgrees`, `TestWorkedExamples`,
  `TestCompactIsIdempotent`, `TestValidationIsTotal`,
  `TestErrorsNameTheRuleAndNeverEchoTheInput`.

## Workflow

```sh
python3 -I generator/go/generate_go.py <slug-or-crate>...      # writes <crate>/implementations/go/
generator/go/check.sh $(python3 -I generator/lang_common.py go 1-europe.rs)
python3 -I generator/difftest_langs.py --lang go --work go-1 <slug-or-crate>...
```
