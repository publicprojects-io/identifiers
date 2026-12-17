# Kotlin validator definitions

`<crate>/defs/kotlin.kt` are the Kotlin twins of `<crate>/defs/rust.rs` (and of
`<crate>/defs/java.java`): one section per Rust section, same order, same `// ==== name`
header. `generate_kotlin.py` takes each package's names, documentation, example, compaction note
and worked examples from the **Rust** def, so the languages cannot drift; from the Kotlin def it
takes only the code and the extra tests. The section's code is pasted inside the identifier
class's `companion object`, so every function is a companion member: `private fun` for the
validator and its helpers, `@JvmStatic fun` (public, with KDoc) for a public extra. The shared
helpers from `helpers.kt` are pasted as private top-level functions of the same file.

## Section shape

```kotlin
// ==== nhs-number
private fun validateCompact(s: String): ErrorKind? {
    // Only digits are allowed (else CHARACTERS), and exactly ten of them (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    val d = digitsOf(s)
    // Weights 10 down to 2 over the first nine digits, modulo 11.
    val remainder = weightedSum(d, intArrayOf(10, 9, 8, 7, 6, 5, 4, 3, 2)) % 11
    val check = if (remainder == 0) 0 else 11 - remainder
    // A check of 10 cannot be written as one digit, so such numbers are never issued.
    if (check == 10 || check != d[9]) {
        return ErrorKind.CHECKSUM
    }
    return null
}
// TESTS
@Test
fun rejectsAWrongCheckDigit() {
    // The last digit is one more than the check digit.
    expect("9434765918", ErrorKind.CHECKSUM)
    // A valid number.
    expect("9434765919", null)
}
```

## Rules

- Only the `// ==== name` line is needed as a header.
- `private fun validateCompact(s: String): ErrorKind?` returns `null` when valid, otherwise
  `ErrorKind.CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE` or `STRUCTURE` — exactly what the Rust
  `validate_compact` returns for the same input, for **every** input including non-ASCII.
  `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets `private fun compactUnchecked(value: String): String`
  with identical results. Other private helpers keep their Rust meaning, in camelCase
  (`baltic_check` -> `balticCheck`), as `private fun`. Constants are `private const val`
  (strings, numbers) or `private val` (arrays: `intArrayOf`). A Rust `pub fn`
  (`luhn_check_passes`) becomes a public companion function with KDoc, written exactly as
  `@JvmStatic` on its own line followed by `fun name(` (the generator finds public extras with
  that pattern, to import them into the tests).
- Shared helpers (from `generator/kotlin/helpers.kt`, copied in as needed): `stripSeparators,
  isDigits, isUpper, isUpperAlnum, checkDigits (vararg lengths, returns ErrorKind?), digitsOf
  (IntArray), number (Long, saturating), field (Int), weightedSum (IntArray, IntArray), modulo
  (String, Int), luhnValid, verhoeffValid, isCalendarDate, isMonthDay`.
- Kotlin strings are UTF-16 like Java's: the Java port (`<crate>/defs/java.java`, verified
  identical to Rust) is the easiest source; port it line for line. Java `s.charAt(i)` is `s[i]`
  (a `Char`); `s[i] - '0'` is an `Int`; `s.length()` is `s.length`; `substring` is the same and
  fine after a length check; Java `s.codePointCount(0, s.length())` is
  `s.codePointCount(0, s.length)`; `Math.floorMod(x, n)` is `Math.floorMod(x, n)` or `x.mod(n)`;
  `long` is `Long` (write `2_000_000_000L`); integer `/` and `%` behave as in Java. Java
  `Character.isDigit` and friends are Unicode-aware: never use Kotlin `isDigit()`, `isLetter()`,
  `isUpperCase()`, `uppercase()` and the like on input — compare with ASCII ranges
  (`c in '0'..'9'`), as the helpers do.
- Kotlin never compares an `Int` with a `Long`: convert with `.toLong()` or write an `L`
  literal (for example against the result of `number`, which is a `Long`).
- A Java early return `ErrorKind shape = checkDigits(s, 10); if (shape != null) return shape;`
  is written `checkDigits(s, 10)?.let { return it }`.
- Carry over every explanatory `//` comment from the Rust section (the Java port has them all).
  Do not write a helper name followed by `(` inside a comment.
- Code must compile with `-Werror -Wextra` (kotlin-maven-plugin 2.2.20, JVM target 17): no unused
  variables or parameters, no `var` that could be `val`, no redundant casts, `!!` or `?.`, no
  name shadowing, no deprecated calls. Prefer `val`.
- Tests after `// TESTS` are kotlin-test `@Test fun` members of the generated test class, which
  imports `validate`, `isValid`, `compact`, `parse`, `parseOrNull` and any public extra from the
  companion, plus `kotlin.test.Test`, `assertEquals`, `assertTrue`, `assertFalse`, `assertNull`,
  `assertNotNull` and `assertFailsWith`, and provides `expect(value: String, expected: ErrorKind?)`
  (`null` means valid). Port every Rust test in the section, with its comments. Name functions in
  camelCase after the Rust test names; do not use the generated names
  `exampleIsValidAndEveryConstructorAgrees`, `workedExamples`, `compactIsIdempotent`,
  `validationIsTotal`, `errorsNameTheRuleAndNeverEchoTheInput`. Remember `$` starts a template in
  Kotlin string literals: write `\$`.
- Four spaces of indentation, K&R braces, braces on every multi-line `if`.

## Workflow

```sh
export JAVA_HOME=$HOME/.sdkman/candidates/java/current
python3 -I generator/kotlin/generate_kotlin.py <slug-or-crate>...      # writes <crate>/implementations/kotlin/
generator/kotlin/check.sh $(python3 -I generator/lang_common.py kotlin 1-europe.rs)
python3 -I generator/difftest_langs.py --lang kotlin --work kotlin-1 <slug-or-crate>...
```
