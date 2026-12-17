# bharat-ayushman-bharat-health-account-number-with-kotlin

Validate the **Ayushman Bharat Health Account (ABHA) Number** of **India** — आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) (भारत (Bhārat)) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`bharat-ayushman-bharat-health-account-number`](https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

**Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:bharat-ayushman-bharat-health-account-number-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>bharat-ayushman-bharat-health-account-number-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.bharat_ayushman_bharat_health_account_number`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber

// A well-formed value passes.
BharatAyushmanBharatHealthAccountNumber.validate("12-3456-7890-1234") // null
BharatAyushmanBharatHealthAccountNumber.isValid("12-3456-7890-1234") // true

// A malformed value fails with the rule it broke.
BharatAyushmanBharatHealthAccountNumber.validate("\u00a72-3456-7890-1234") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException
import kotlin.test.*

val typed = "12-3456-7890-1234"
if (BharatAyushmanBharatHealthAccountNumber.validate(typed) == null) {
    // Accept the value.
}
assertTrue(BharatAyushmanBharatHealthAccountNumber.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = BharatAyushmanBharatHealthAccountNumber.validate("\u00a72-3456-7890-1234")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException
import kotlin.test.*

val id = BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234")
assertEquals("12345678901234", id.value)
assertEquals("stored 14 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException
import kotlin.test.*

assertEquals("12345678901234", BharatAyushmanBharatHealthAccountNumber.compact("12-3456-7890-1234"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException
import kotlin.test.*

val inputs = listOf("12-3456-7890-1234", "\u00a72-3456-7890-1234", "")
val accepted = inputs.filter { BharatAyushmanBharatHealthAccountNumber.isValid(it) }
assertEquals(listOf("12-3456-7890-1234"), accepted)

val problems = inputs.mapNotNull { BharatAyushmanBharatHealthAccountNumber.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { BharatAyushmanBharatHealthAccountNumber.parse("\u00a72-3456-7890-1234") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(BharatAyushmanBharatHealthAccountNumber.parseOrNull("\u00a72-3456-7890-1234"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `null` |
| `1234567890123` | `ErrorKind.LENGTH` |
| `§2-3456-7890-1234` | `ErrorKind.CHARACTERS` |

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Validation rules

Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2-3456-7890-1234` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BharatAyushmanBharatHealthAccountNumber.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `BharatAyushmanBharatHealthAccountNumber.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `BharatAyushmanBharatHealthAccountNumber.compact(value: String): String` | The normalized form that is validated and stored. |
| `BharatAyushmanBharatHealthAccountNumber` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `BharatAyushmanBharatHealthAccountNumber` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `bharat-ayushman-bharat-health-account-number` for every input.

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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- [Specification](spec/index.md)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
