# Java validator definitions

`<crate>/defs/java.java` are the Java twins of `<crate>/defs/rust.rs` (and of
`<crate>/defs/typescript.ts`): one section per Rust section, same order, same `// ==== name` header.
`generate_java.py` takes each package's names, documentation, example, compaction note and
worked examples from the **Rust** def, so the languages cannot drift; from the Java def it takes
only the code and the extra tests. The section's code is pasted inside the identifier's
`public final class`, so every function is a `private static` method.

## Section shape

```java
// ==== nhs-number
private static ErrorKind validateCompact(String s) {
    // Only digits are allowed (else CHARACTERS), and exactly ten of them (else LENGTH).
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    int[] d = digitsOf(s);
    // Weights 10 down to 2 over the first nine digits, modulo 11.
    int remainder = weightedSum(d, new int[] {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    int check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued.
    if (check == 10 || check != d[9]) {
        return ErrorKind.CHECKSUM;
    }
    return null;
}
// TESTS
@Test
void rejectsAWrongCheckDigit() {
    // The last digit is one more than the check digit.
    expect("9434765918", ErrorKind.CHECKSUM);
    // A valid number.
    expect("9434765919", null);
}
```

## Rules

- Only the `// ==== name` line is needed as a header.
- `private static ErrorKind validateCompact(String s)` returns `null` when valid, otherwise
  `ErrorKind.CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE` or `STRUCTURE` — exactly what the Rust
  `validate_compact` returns for the same input, for **every** input including non-ASCII.
  `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets `private static String compactUnchecked(String value)`
  with identical results (input is never null). Other private helpers keep their Rust meaning, in
  camelCase (`baltic_check` -> `balticCheck`), as `private static`. A Rust `pub fn`
  (`luhn_check_passes`) becomes a `public static` method (`luhnCheckPasses`) with Javadoc.
- Shared helpers (from `generator/java/helpers.java`, copied in as needed): `stripSeparators,
  isDigits, isUpper, isUpperAlnum, checkDigits (int... lengths, returns ErrorKind or null),
  digitsOf (int[]), number (long), field (int), weightedSum (int[], int[]), modulo (String, int),
  luhnValid, verhoeffValid, isCalendarDate, isMonthDay`.
- Java strings are UTF-16, like JavaScript's: the TypeScript port is usually the easiest source.
  Rust `s.len()` after an ASCII check is `s.length()`; Rust `s.chars().count()` is
  `s.codePointCount(0, s.length())`. Rust byte `b[i]` is `s.charAt(i)`. Rust `rem_euclid(n)` is
  `Math.floorMod(x, n)`. Use `long` where a Rust `u64` value can exceed `int`. `substring` is
  fine after a length check.
- Carry over every explanatory `//` comment from the Rust section. Do not write a helper name
  followed by `(` inside a comment.
- Code must compile with `--release 17 -Xlint:all -Werror` (switch expressions and pattern
  matching for `instanceof` are fine; no raw types, no fall-through without a comment).
- Tests after `// TESTS` are JUnit 5 `@Test` methods inside the generated test class, which
  statically imports every public static method of the identifier class (`validate`, `compact`,
  `parse`, any public extra) and provides `expect(String value, ErrorKind expected)` (`null`
  means valid). Port every Rust test in the section, with its comments. Name methods in
  camelCase after the Rust test names; do not use the generated names
  `exampleIsValidAndEveryConstructorAgrees`, `workedExamples`, `compactIsIdempotent`,
  `validationIsTotal`, `errorsNameTheRuleAndNeverEchoTheInput`.
- Four spaces of indentation, K&R braces, braces on every `if`.

## Workflow

```sh
python3 -I generator/java/generate_java.py <slug-or-crate>...      # writes <crate>/implementations/java/
generator/java/check.sh $(python3 -I generator/lang_common.py java 1-europe.rs)
python3 -I generator/difftest_langs.py --lang java --work java-1 <slug-or-crate>...
```
