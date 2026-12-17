# sverige-personnummer-with-kotlin

Validate the **Personal Identity Number** of **Sweden** — Personnummer (Sverige) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

**Where to find it:** Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

| | |
|---|---|
| Country | Sweden (Sverige), ISO 3166 code `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:sverige-personnummer-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>sverige-personnummer-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.sverige_personnummer`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.sverige_personnummer.SverigePersonnummer

// A well-formed value passes.
SverigePersonnummer.validate("811218-9876") // null
SverigePersonnummer.isValid("811218-9876") // true

// A malformed value fails with the rule it broke.
SverigePersonnummer.validate("\u00a711218-9876") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.sverige_personnummer.SverigePersonnummer
import io.publicprojects.sverige_personnummer.ErrorKind
import io.publicprojects.sverige_personnummer.IdentifierException
import kotlin.test.*

val typed = "811218-9876"
if (SverigePersonnummer.validate(typed) == null) {
    // Accept the value.
}
assertTrue(SverigePersonnummer.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.sverige_personnummer.SverigePersonnummer
import io.publicprojects.sverige_personnummer.ErrorKind
import io.publicprojects.sverige_personnummer.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = SverigePersonnummer.validate("\u00a711218-9876")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.sverige_personnummer.SverigePersonnummer
import io.publicprojects.sverige_personnummer.ErrorKind
import io.publicprojects.sverige_personnummer.IdentifierException
import kotlin.test.*

val id = SverigePersonnummer.parse("811218-9876")
assertEquals("8112189876", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.sverige_personnummer.SverigePersonnummer
import io.publicprojects.sverige_personnummer.ErrorKind
import io.publicprojects.sverige_personnummer.IdentifierException
import kotlin.test.*

assertEquals("8112189876", SverigePersonnummer.compact("811218-9876"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.sverige_personnummer.SverigePersonnummer
import io.publicprojects.sverige_personnummer.ErrorKind
import io.publicprojects.sverige_personnummer.IdentifierException
import kotlin.test.*

val inputs = listOf("811218-9876", "\u00a711218-9876", "")
val accepted = inputs.filter { SverigePersonnummer.isValid(it) }
assertEquals(listOf("811218-9876"), accepted)

val problems = inputs.mapNotNull { SverigePersonnummer.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.sverige_personnummer.SverigePersonnummer
import io.publicprojects.sverige_personnummer.ErrorKind
import io.publicprojects.sverige_personnummer.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { SverigePersonnummer.parse("\u00a711218-9876") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(SverigePersonnummer.parseOrNull("\u00a711218-9876"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `811218-9876` | `null` |
| `811228-9874` | `null` |
| `19811228-9874` | `null` |
| `198112289874` | `null` |
| `198102909874` | `ErrorKind.DATE` |
| `811228-9875` | `ErrorKind.CHECKSUM` |
| `19810230-9874` | `ErrorKind.DATE` |
| `811228-987` | `ErrorKind.LENGTH` |
| `81122x-9874` | `ErrorKind.CHARACTERS` |
| `811218+9876` | `null` |
| `811278-9873` | `null` |
| `20000229-2399` | `null` |
| `19000229-2399` | `ErrorKind.DATE` |
| `19811218-9877` | `ErrorKind.CHECKSUM` |
| `§11218-9876` | `ErrorKind.CHARACTERS` |

## Format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Validation rules

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `81122x-9874` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `811228-987` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `198102909874` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `811228-9875` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SverigePersonnummer.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `SverigePersonnummer.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `SverigePersonnummer.compact(value: String): String` | The normalized form that is validated and stored. |
| `SverigePersonnummer` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `SverigePersonnummer` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `sverige-personnummer` for every input.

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

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- [Specification](spec/index.md)
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
