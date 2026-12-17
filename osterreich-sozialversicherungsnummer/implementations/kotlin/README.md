# osterreich-sozialversicherungsnummer-with-kotlin

Validate the **Social Insurance Number (SVNR)** of **Austria** — Sozialversicherungsnummer (SVNR) (Österreich) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`osterreich-sozialversicherungsnummer`](https://github.com/publicprojects-io/osterreich-sozialversicherungsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

| | |
|---|---|
| Country | Austria (Österreich), ISO 3166 code `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:osterreich-sozialversicherungsnummer-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>osterreich-sozialversicherungsnummer-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.osterreich_sozialversicherungsnummer`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer

// A well-formed value passes.
OsterreichSozialversicherungsnummer.validate("1237 010180") // null
OsterreichSozialversicherungsnummer.isValid("1237 010180") // true

// A malformed value fails with the rule it broke.
OsterreichSozialversicherungsnummer.validate("\u00a7237 010180") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException
import kotlin.test.*

val typed = "1237 010180"
if (OsterreichSozialversicherungsnummer.validate(typed) == null) {
    // Accept the value.
}
assertTrue(OsterreichSozialversicherungsnummer.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = OsterreichSozialversicherungsnummer.validate("\u00a7237 010180")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException
import kotlin.test.*

val id = OsterreichSozialversicherungsnummer.parse("1237 010180")
assertEquals("1237010180", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException
import kotlin.test.*

assertEquals("1237010180", OsterreichSozialversicherungsnummer.compact("1237 010180"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException
import kotlin.test.*

val inputs = listOf("1237 010180", "\u00a7237 010180", "")
val accepted = inputs.filter { OsterreichSozialversicherungsnummer.isValid(it) }
assertEquals(listOf("1237 010180"), accepted)

val problems = inputs.mapNotNull { OsterreichSozialversicherungsnummer.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { OsterreichSozialversicherungsnummer.parse("\u00a7237 010180") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(OsterreichSozialversicherungsnummer.parseOrNull("\u00a7237 010180"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1237 010180` | `null` |
| `1238 010180` | `ErrorKind.CHECKSUM` |
| `1237 320180` | `ErrorKind.DATE` |
| `1237 01018` | `ErrorKind.LENGTH` |
| `0237010180` | `ErrorKind.STRUCTURE` |
| `§237 010180` | `ErrorKind.CHARACTERS` |

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Validation rules

Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§237 010180` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1237 01018` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0237010180` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `1237 320180` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1238 010180` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `OsterreichSozialversicherungsnummer.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `OsterreichSozialversicherungsnummer.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `OsterreichSozialversicherungsnummer.compact(value: String): String` | The normalized form that is validated and stored. |
| `OsterreichSozialversicherungsnummer` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `OsterreichSozialversicherungsnummer` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `osterreich-sozialversicherungsnummer` for every input.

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

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- [Specification](spec/index.md)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
