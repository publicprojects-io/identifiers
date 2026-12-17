# united-kingdom-national-health-service-number-with-kotlin

Validate the **National Health Service (NHS) Number** of **United Kingdom** in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`united-kingdom-national-health-service-number`](https://github.com/publicprojects-io/united-kingdom-national-health-service-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

**Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:united-kingdom-national-health-service-number-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>united-kingdom-national-health-service-number-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.united_kingdom_national_health_service_number`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber

// A well-formed value passes.
UnitedKingdomNationalHealthServiceNumber.validate("943 476 5919") // null
UnitedKingdomNationalHealthServiceNumber.isValid("943 476 5919") // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalHealthServiceNumber.validate("\u00a743 476 5919") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException
import kotlin.test.*

val typed = "943 476 5919"
if (UnitedKingdomNationalHealthServiceNumber.validate(typed) == null) {
    // Accept the value.
}
assertTrue(UnitedKingdomNationalHealthServiceNumber.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = UnitedKingdomNationalHealthServiceNumber.validate("\u00a743 476 5919")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException
import kotlin.test.*

val id = UnitedKingdomNationalHealthServiceNumber.parse("943 476 5919")
assertEquals("9434765919", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException
import kotlin.test.*

assertEquals("9434765919", UnitedKingdomNationalHealthServiceNumber.compact("943 476 5919"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException
import kotlin.test.*

val inputs = listOf("943 476 5919", "\u00a743 476 5919", "")
val accepted = inputs.filter { UnitedKingdomNationalHealthServiceNumber.isValid(it) }
assertEquals(listOf("943 476 5919"), accepted)

val problems = inputs.mapNotNull { UnitedKingdomNationalHealthServiceNumber.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { UnitedKingdomNationalHealthServiceNumber.parse("\u00a743 476 5919") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(UnitedKingdomNationalHealthServiceNumber.parseOrNull("\u00a743 476 5919"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `null` |
| `9434765919` | `null` |
| `943 476 5900` | `null` |
| `999 999 9999` | `null` |
| `943 476 5918` | `ErrorKind.CHECKSUM` |
| `943 476 5960` | `ErrorKind.CHECKSUM` |
| `943 476 591` | `ErrorKind.LENGTH` |
| `943 476 59190` | `ErrorKind.LENGTH` |
| `943 476 591X` | `ErrorKind.CHARACTERS` |
| (empty string) | `ErrorKind.CHARACTERS` |
| `9434765080` | `null` |
| `9434765030` | `ErrorKind.CHECKSUM` |
| `9434765918` | `ErrorKind.CHECKSUM` |
| `§43 476 5919` | `ErrorKind.CHARACTERS` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `943 476 591` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalHealthServiceNumber.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `UnitedKingdomNationalHealthServiceNumber.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalHealthServiceNumber.compact(value: String): String` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalHealthServiceNumber` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `UnitedKingdomNationalHealthServiceNumber` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-health-service-number` for every input.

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

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
