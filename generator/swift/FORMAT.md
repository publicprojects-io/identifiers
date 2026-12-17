# Swift validator definitions

`<crate>/defs/swift.swift` are the Swift twins of `<crate>/defs/rust.rs` (and of
`<crate>/defs/go.go`): one section per Rust section, same order, same `// ==== name` header.
`generate_swift.py` takes each package's names, documentation, example, compaction note and
worked examples from the **Rust** def, so the languages cannot drift; from the Swift def it takes
only the code and the extra tests. The section's code is pasted at file scope after the public
API (`ErrorKind` and the identifier struct), so every function is a file-scope `private func`.

## Section shape

```swift
// ==== nhs-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if let e = checkDigits(s, 10) {
        return e
    }
    let d = digitsOf(s)
    // Weights 10 down to 2 over the first nine digits, modulo 11.
    let remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    let check = remainder == 0 ? 0 : 11 - remainder
    // A check of 10 cannot be written as one digit, so such numbers are never issued.
    if check == 10 || check != d[9] {
        return .checksum
    }
    return nil
}
// TESTS
func testRejectsAWrongCheckDigit() {
    // The last digit is one more than the check digit.
    expect("9434765918", .checksum)
    // A valid number.
    expect("9434765919", nil)
}
```

## Rules

- Only the `// ==== name` line is needed as a header.
- `private func validateCompact(_ s: [UInt8]) -> ErrorKind?` receives the **UTF-8 bytes** of the
  compact form and returns `nil` when valid, otherwise `.characters`, `.length`, `.checksum`,
  `.date` or `.structure` — exactly what the Rust `validate_compact` returns for the same input,
  for **every** input including non-ASCII. `difftest_langs.py` checks this on ~500,000 inputs.
- Byte semantics, like Rust and Go (the Go defs are usually the easiest source): `s.len()` is
  `s.count`; `s.as_bytes()[i]` is `s[i]` (a `UInt8`); `b'A'` is `UInt8(ascii: "A")`;
  `s.chars().count()` is the helper `scalarCount(s)`. Never use `String`/`Character` APIs in
  validator logic: Swift `String` compares by canonical equivalence and counts grapheme clusters.
- Slicing: `&s[a..b]` is `s[a..<b]`, an `ArraySlice<UInt8>` that keeps the **parent's indices**.
  Pass slices straight to helpers (they take `some Collection<UInt8>`), but before indexing a
  slice by position or keeping it as a new "string", wrap it: `let ten = Array(s[2...])`. To
  compare bytes with text use `s[0..<2].elementsEqual("AB".utf8)`; to look a byte up in a table
  use `Array("LMNPQRSTUV".utf8).firstIndex(of: b)`.
- Integers: `Int` may be 32-bit on watchOS, so `number` returns `UInt64` (saturating at `UInt64.max`) and `field` saturates at `Int32.max`. **Swift traps on overflow, out-of-range
  indexes and division by zero**, so every index must be proven in range by an earlier length
  check (as in Rust), and arithmetic must not overflow (use `&+`, `&*` only where Rust wraps). A trap in the difftest runner aborts the run.
  Rust `rem_euclid(n)` is `((x % n) + n) % n`.
- A Rust section that defines `fn compact` gets
  `private func compactUnchecked(_ value: [UInt8]) -> [UInt8]` with byte-identical results (only
  cut at character boundaries, as Rust must, so the bytes stay valid UTF-8). Other private
  helpers keep their Rust meaning, in camelCase (`baltic_check` -> `balticCheck`), as
  file-scope `private func`. A Rust `pub fn` (`luhn_check_passes`) becomes a public static
  function in an extension of the identifier type, written with the placeholder `__TYPE__`
  (replaced by the type name), with a `///` doc comment:

  ```swift
  extension __TYPE__ {
      /// Whether ... .
      ///
      /// - Parameter value: ...
      /// - Returns: ...
      public static func luhnCheckPasses(_ value: String) -> Bool {
          luhnValid(compactUnchecked(Array(value.utf8)))
      }
  }
  ```
- Shared helpers (from `generator/swift/helpers.swift`, copied in as needed; byte arguments are
  `some Collection<UInt8>`): `stripSeparators ([UInt8] -> [UInt8]), isDigits, isUpper,
  isUpperAlnum, checkDigits (s, lengths: Int..., returns ErrorKind?), digitsOf ([Int]), number
  (UInt64, saturating), field (Int, saturating at Int32.max), weightedSum ([Int], [Int]), modulo (s, Int), luhnValid,
  verhoeffValid, isCalendarDate, isMonthDay, scalarCount`. A helper is copied when its name is
  followed by `(` in code, so do not write a helper name followed by `(` inside a comment.
- Carry over every explanatory `//` comment from the Rust section.
- Code must build with `-warnings-as-errors`: no unused values, `let` where nothing mutates,
  no `var` never mutated, no unreachable code. Four spaces of indentation. No imports, no
  Foundation.
- Tests after `// TESTS` are XCTest methods `func testXxx()` (add `throws` if they use `try`)
  pasted inside the generated `final class <Ty>Tests: XCTestCase`, which imports Foundation,
  XCTest and the module, and provides `expect(_ value: String, _ want: ErrorKind?)` (`nil` means
  valid) and `sameBytes(_ a: String, _ b: String)` (byte equality). Use the public API through
  `__TYPE__` (`__TYPE__.compact(...)`, `__TYPE__.luhnCheckPasses(...)`). Port every Rust test in
  the section, with its comments. Name methods `test` + the Rust test name in PascalCase; do not
  use the generated names `testExampleIsValidAndEveryConstructorAgrees`, `testWorkedExamples`,
  `testCompactIsIdempotent`, `testValidationIsTotal`,
  `testErrorsNameTheRuleAndNeverEchoTheInput`.

## Workflow

```sh
python3 -I generator/swift/generate_swift.py <slug-or-crate>...   # writes <crate>/implementations/swift/
generator/swift/check.sh $(python3 -I generator/lang_common.py swift 1-europe.rs)
python3 -I generator/difftest_langs.py --lang swift --work swift-1 <slug-or-crate>...
```

`check.sh` builds with `-warnings-as-errors`, runs `swift test`, removes `.build`, and checks
`JOBS` packages at a time (default 4).
