# ukrayina-rnokpp-with-kotlin

Validate the **Taxpayer Registration Card Number (RNOKPP)** of **Ukraine** — Реєстраційний номер облікової картки платника податків (РНОКПП) (Україна (Ukrayina)) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`ukrayina-rnokpp`](https://github.com/publicprojects-io/ukrayina-rnokpp/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

**Where to find it:** Printed on the Taxpayer Registration Card (Картка платника податків) and required for employment, banking, and Ukraine's mandatory state social (including health) insurance records.

| | |
|---|---|
| Country | Ukraine (Україна (Ukrayina)), ISO 3166 code `UA` |
| Identifier | Taxpayer Registration Card Number (RNOKPP) |
| Native name | Реєстраційний номер облікової картки платника податків (РНОКПП) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:ukrayina-rnokpp-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>ukrayina-rnokpp-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.ukrayina_rnokpp`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp

// A well-formed value passes.
UkrayinaRnokpp.validate("3006321856") // null
UkrayinaRnokpp.isValid("3006321856") // true

// A malformed value fails with the rule it broke.
UkrayinaRnokpp.validate("\u00a7006321856") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp
import io.publicprojects.ukrayina_rnokpp.ErrorKind
import io.publicprojects.ukrayina_rnokpp.IdentifierException
import kotlin.test.*

val typed = "3006321856"
if (UkrayinaRnokpp.validate(typed) == null) {
    // Accept the value.
}
assertTrue(UkrayinaRnokpp.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp
import io.publicprojects.ukrayina_rnokpp.ErrorKind
import io.publicprojects.ukrayina_rnokpp.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = UkrayinaRnokpp.validate("\u00a7006321856")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp
import io.publicprojects.ukrayina_rnokpp.ErrorKind
import io.publicprojects.ukrayina_rnokpp.IdentifierException
import kotlin.test.*

val id = UkrayinaRnokpp.parse("3006321856")
assertEquals("3006321856", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp
import io.publicprojects.ukrayina_rnokpp.ErrorKind
import io.publicprojects.ukrayina_rnokpp.IdentifierException
import kotlin.test.*

assertEquals("3006321856", UkrayinaRnokpp.compact("3006321856"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp
import io.publicprojects.ukrayina_rnokpp.ErrorKind
import io.publicprojects.ukrayina_rnokpp.IdentifierException
import kotlin.test.*

val inputs = listOf("3006321856", "\u00a7006321856", "")
val accepted = inputs.filter { UkrayinaRnokpp.isValid(it) }
assertEquals(listOf("3006321856"), accepted)

val problems = inputs.mapNotNull { UkrayinaRnokpp.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp
import io.publicprojects.ukrayina_rnokpp.ErrorKind
import io.publicprojects.ukrayina_rnokpp.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { UkrayinaRnokpp.parse("\u00a7006321856") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(UkrayinaRnokpp.parseOrNull("\u00a7006321856"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3006321856` | `null` |
| `300632185` | `ErrorKind.LENGTH` |
| `0006321856` | `ErrorKind.CHECKSUM` |
| `§006321856` | `ErrorKind.CHARACTERS` |

## Format

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

## Validation rules

Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§006321856` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `300632185` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0006321856` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UkrayinaRnokpp.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `UkrayinaRnokpp.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `UkrayinaRnokpp.compact(value: String): String` | The normalized form that is validated and stored. |
| `UkrayinaRnokpp` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `UkrayinaRnokpp` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `ukrayina-rnokpp` for every input.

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

- [Taxpayer Identification Number#Ukraine](https://en.wikipedia.org/wiki/Taxpayer_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-input` and `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
