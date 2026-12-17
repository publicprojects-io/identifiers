# taiwan-guomin-shenfenzheng-tongyi-bianhao-with-kotlin

Validate the **National Identification Card Number** of **Taiwan** — 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/rust): same rules, same results.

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

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:taiwan-guomin-shenfenzheng-tongyi-bianhao-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>taiwan-guomin-shenfenzheng-tongyi-bianhao-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao

// A well-formed value passes.
TaiwanGuominShenfenzhengTongyiBianhao.validate("A123456789") // null
TaiwanGuominShenfenzhengTongyiBianhao.isValid("A123456789") // true

// A malformed value fails with the rule it broke.
TaiwanGuominShenfenzhengTongyiBianhao.validate("\u00a7123456789") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.ErrorKind
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.IdentifierException
import kotlin.test.*

val typed = "A123456789"
if (TaiwanGuominShenfenzhengTongyiBianhao.validate(typed) == null) {
    // Accept the value.
}
assertTrue(TaiwanGuominShenfenzhengTongyiBianhao.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.ErrorKind
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = TaiwanGuominShenfenzhengTongyiBianhao.validate("\u00a7123456789")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.ErrorKind
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.IdentifierException
import kotlin.test.*

val id = TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789")
assertEquals("A123456789", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.ErrorKind
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.IdentifierException
import kotlin.test.*

assertEquals("A123456789", TaiwanGuominShenfenzhengTongyiBianhao.compact("A123456789"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.ErrorKind
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.IdentifierException
import kotlin.test.*

val inputs = listOf("A123456789", "\u00a7123456789", "")
val accepted = inputs.filter { TaiwanGuominShenfenzhengTongyiBianhao.isValid(it) }
assertEquals(listOf("A123456789"), accepted)

val problems = inputs.mapNotNull { TaiwanGuominShenfenzhengTongyiBianhao.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.ErrorKind
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { TaiwanGuominShenfenzhengTongyiBianhao.parse("\u00a7123456789") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(TaiwanGuominShenfenzhengTongyiBianhao.parseOrNull("\u00a7123456789"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456789` | `null` |
| `A12345678` | `ErrorKind.LENGTH` |
| `0123456789` | `ErrorKind.STRUCTURE` |
| `B123456789` | `ErrorKind.CHECKSUM` |
| `§123456789` | `ErrorKind.CHARACTERS` |

## Format

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

## Validation rules

A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456789` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `A12345678` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456789` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `B123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `TaiwanGuominShenfenzhengTongyiBianhao.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `TaiwanGuominShenfenzhengTongyiBianhao.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `TaiwanGuominShenfenzhengTongyiBianhao.compact(value: String): String` | The normalized form that is validated and stored. |
| `TaiwanGuominShenfenzhengTongyiBianhao` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `TaiwanGuominShenfenzhengTongyiBianhao` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
- [Specification](spec/index.md)
- Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
