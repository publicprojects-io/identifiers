# romania-cod-numeric-personal-with-kotlin

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:romania-cod-numeric-personal-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>romania-cod-numeric-personal-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.romania_cod_numeric_personal`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal

// A well-formed value passes.
RomaniaCodNumericPersonal.validate("1800101221144") // null
RomaniaCodNumericPersonal.isValid("1800101221144") // true

// A malformed value fails with the rule it broke.
RomaniaCodNumericPersonal.validate("\u00a7800101221144") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal
import io.publicprojects.romania_cod_numeric_personal.ErrorKind
import io.publicprojects.romania_cod_numeric_personal.IdentifierException
import kotlin.test.*

val typed = "1800101221144"
if (RomaniaCodNumericPersonal.validate(typed) == null) {
    // Accept the value.
}
assertTrue(RomaniaCodNumericPersonal.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal
import io.publicprojects.romania_cod_numeric_personal.ErrorKind
import io.publicprojects.romania_cod_numeric_personal.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = RomaniaCodNumericPersonal.validate("\u00a7800101221144")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal
import io.publicprojects.romania_cod_numeric_personal.ErrorKind
import io.publicprojects.romania_cod_numeric_personal.IdentifierException
import kotlin.test.*

val id = RomaniaCodNumericPersonal.parse("1800101221144")
assertEquals("1800101221144", id.value)
assertEquals("stored 13 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal
import io.publicprojects.romania_cod_numeric_personal.ErrorKind
import io.publicprojects.romania_cod_numeric_personal.IdentifierException
import kotlin.test.*

assertEquals("1800101221144", RomaniaCodNumericPersonal.compact("1800101221144"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal
import io.publicprojects.romania_cod_numeric_personal.ErrorKind
import io.publicprojects.romania_cod_numeric_personal.IdentifierException
import kotlin.test.*

val inputs = listOf("1800101221144", "\u00a7800101221144", "")
val accepted = inputs.filter { RomaniaCodNumericPersonal.isValid(it) }
assertEquals(listOf("1800101221144"), accepted)

val problems = inputs.mapNotNull { RomaniaCodNumericPersonal.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal
import io.publicprojects.romania_cod_numeric_personal.ErrorKind
import io.publicprojects.romania_cod_numeric_personal.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { RomaniaCodNumericPersonal.parse("\u00a7800101221144") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(RomaniaCodNumericPersonal.parseOrNull("\u00a7800101221144"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1800101221144` | `null` |
| `1800101221145` | `ErrorKind.CHECKSUM` |
| `1800101991144` | `ErrorKind.STRUCTURE` |
| `1800231221144` | `ErrorKind.DATE` |
| `180010122114` | `ErrorKind.LENGTH` |
| `180010122114x` | `ErrorKind.CHARACTERS` |
| `5000229510010` | `null` |
| `7990229010012` | `null` |
| `1800101010041` | `null` |
| `0800101221144` | `ErrorKind.STRUCTURE` |
| `1800101471144` | `ErrorKind.STRUCTURE` |
| `3000229010010` | `ErrorKind.DATE` |
| `§800101221144` | `ErrorKind.CHARACTERS` |

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Validation rules

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `180010122114x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `180010122114` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1800101991144` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `1800231221144` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1800101221145` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RomaniaCodNumericPersonal.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `RomaniaCodNumericPersonal.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `RomaniaCodNumericPersonal.compact(value: String): String` | The normalized form that is validated and stored. |
| `RomaniaCodNumericPersonal` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `RomaniaCodNumericPersonal` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `romania-cod-numeric-personal` for every input.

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

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- [Specification](spec/index.md)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
