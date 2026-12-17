# eire-individual-health-identifier-with-kotlin

Validate the **Individual Health Identifier (IHI)** of **Eire** — Individual Health Identifier (IHI) (Éire / Eire) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`eire-individual-health-identifier`](https://github.com/publicprojects-io/eire-individual-health-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

**Where to find it:** HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

| | |
|---|---|
| Country | Eire (Éire / Eire), ISO 3166 code `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:eire-individual-health-identifier-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>eire-individual-health-identifier-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.eire_individual_health_identifier`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier

// A well-formed value passes.
EireIndividualHealthIdentifier.validate("1234567890") // null
EireIndividualHealthIdentifier.isValid("1234567890") // true

// A malformed value fails with the rule it broke.
EireIndividualHealthIdentifier.validate("\u00a7234567890") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier
import io.publicprojects.eire_individual_health_identifier.ErrorKind
import io.publicprojects.eire_individual_health_identifier.IdentifierException
import kotlin.test.*

val typed = "1234567890"
if (EireIndividualHealthIdentifier.validate(typed) == null) {
    // Accept the value.
}
assertTrue(EireIndividualHealthIdentifier.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier
import io.publicprojects.eire_individual_health_identifier.ErrorKind
import io.publicprojects.eire_individual_health_identifier.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = EireIndividualHealthIdentifier.validate("\u00a7234567890")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier
import io.publicprojects.eire_individual_health_identifier.ErrorKind
import io.publicprojects.eire_individual_health_identifier.IdentifierException
import kotlin.test.*

val id = EireIndividualHealthIdentifier.parse("1234567890")
assertEquals("1234567890", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier
import io.publicprojects.eire_individual_health_identifier.ErrorKind
import io.publicprojects.eire_individual_health_identifier.IdentifierException
import kotlin.test.*

assertEquals("1234567890", EireIndividualHealthIdentifier.compact("1234567890"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier
import io.publicprojects.eire_individual_health_identifier.ErrorKind
import io.publicprojects.eire_individual_health_identifier.IdentifierException
import kotlin.test.*

val inputs = listOf("1234567890", "\u00a7234567890", "")
val accepted = inputs.filter { EireIndividualHealthIdentifier.isValid(it) }
assertEquals(listOf("1234567890"), accepted)

val problems = inputs.mapNotNull { EireIndividualHealthIdentifier.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier
import io.publicprojects.eire_individual_health_identifier.ErrorKind
import io.publicprojects.eire_individual_health_identifier.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { EireIndividualHealthIdentifier.parse("\u00a7234567890") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(EireIndividualHealthIdentifier.parseOrNull("\u00a7234567890"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234567890` | `null` |
| `123456789` | `ErrorKind.LENGTH` |
| `§234567890` | `ErrorKind.CHARACTERS` |

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Validation rules

Ten digits. The Health Service Executive does not publish a check algorithm.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234567890` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EireIndividualHealthIdentifier.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `EireIndividualHealthIdentifier.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `EireIndividualHealthIdentifier.compact(value: String): String` | The normalized form that is validated and stored. |
| `EireIndividualHealthIdentifier` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `EireIndividualHealthIdentifier` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `eire-individual-health-identifier` for every input.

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

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- [Specification](spec/index.md)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
