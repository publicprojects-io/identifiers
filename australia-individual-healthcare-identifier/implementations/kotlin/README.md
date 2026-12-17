# australia-individual-healthcare-identifier-with-kotlin

Validate the **Individual Healthcare Identifier (IHI)** of **Australia** in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`australia-individual-healthcare-identifier`](https://github.com/publicprojects-io/australia-individual-healthcare-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

**Where to find it:** Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

| | |
|---|---|
| Country | Australia, ISO 3166 code `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:australia-individual-healthcare-identifier-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>australia-individual-healthcare-identifier-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.australia_individual_healthcare_identifier`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.australia_individual_healthcare_identifier.AustraliaIndividualHealthcareIdentifier

// A well-formed value passes.
AustraliaIndividualHealthcareIdentifier.validate("8003 6087 6543 2109") // null
AustraliaIndividualHealthcareIdentifier.isValid("8003 6087 6543 2109") // true

// A malformed value fails with the rule it broke.
AustraliaIndividualHealthcareIdentifier.validate("\u00a7003 6087 6543 2109") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.australia_individual_healthcare_identifier.AustraliaIndividualHealthcareIdentifier
import io.publicprojects.australia_individual_healthcare_identifier.ErrorKind
import io.publicprojects.australia_individual_healthcare_identifier.IdentifierException
import kotlin.test.*

val typed = "8003 6087 6543 2109"
if (AustraliaIndividualHealthcareIdentifier.validate(typed) == null) {
    // Accept the value.
}
assertTrue(AustraliaIndividualHealthcareIdentifier.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.australia_individual_healthcare_identifier.AustraliaIndividualHealthcareIdentifier
import io.publicprojects.australia_individual_healthcare_identifier.ErrorKind
import io.publicprojects.australia_individual_healthcare_identifier.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = AustraliaIndividualHealthcareIdentifier.validate("\u00a7003 6087 6543 2109")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.australia_individual_healthcare_identifier.AustraliaIndividualHealthcareIdentifier
import io.publicprojects.australia_individual_healthcare_identifier.ErrorKind
import io.publicprojects.australia_individual_healthcare_identifier.IdentifierException
import kotlin.test.*

val id = AustraliaIndividualHealthcareIdentifier.parse("8003 6087 6543 2109")
assertEquals("8003608765432109", id.value)
assertEquals("stored 16 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.australia_individual_healthcare_identifier.AustraliaIndividualHealthcareIdentifier
import io.publicprojects.australia_individual_healthcare_identifier.ErrorKind
import io.publicprojects.australia_individual_healthcare_identifier.IdentifierException
import kotlin.test.*

assertEquals("8003608765432109", AustraliaIndividualHealthcareIdentifier.compact("8003 6087 6543 2109"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.australia_individual_healthcare_identifier.AustraliaIndividualHealthcareIdentifier
import io.publicprojects.australia_individual_healthcare_identifier.ErrorKind
import io.publicprojects.australia_individual_healthcare_identifier.IdentifierException
import kotlin.test.*

val inputs = listOf("8003 6087 6543 2109", "\u00a7003 6087 6543 2109", "")
val accepted = inputs.filter { AustraliaIndividualHealthcareIdentifier.isValid(it) }
assertEquals(listOf("8003 6087 6543 2109"), accepted)

val problems = inputs.mapNotNull { AustraliaIndividualHealthcareIdentifier.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.australia_individual_healthcare_identifier.AustraliaIndividualHealthcareIdentifier
import io.publicprojects.australia_individual_healthcare_identifier.ErrorKind
import io.publicprojects.australia_individual_healthcare_identifier.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { AustraliaIndividualHealthcareIdentifier.parse("\u00a7003 6087 6543 2109") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(AustraliaIndividualHealthcareIdentifier.parseOrNull("\u00a7003 6087 6543 2109"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8003 6087 6543 2109` | `null` |
| `800360876543210` | `ErrorKind.LENGTH` |
| `0003608765432109` | `ErrorKind.STRUCTURE` |
| `8003600765432109` | `ErrorKind.CHECKSUM` |
| `§003 6087 6543 2109` | `ErrorKind.CHARACTERS` |

## Format

16 digits assigned by the Healthcare Identifiers Service.

## Validation rules

Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§003 6087 6543 2109` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `800360876543210` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0003608765432109` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8003600765432109` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AustraliaIndividualHealthcareIdentifier.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `AustraliaIndividualHealthcareIdentifier.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `AustraliaIndividualHealthcareIdentifier.compact(value: String): String` | The normalized form that is validated and stored. |
| `AustraliaIndividualHealthcareIdentifier` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `AustraliaIndividualHealthcareIdentifier` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `australia-individual-healthcare-identifier` for every input.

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

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- [Specification](spec/index.md)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
