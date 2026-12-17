# pilipinas-philsys-card-number-with-kotlin

Validate the **PhilSys Card Number (PCN)** of **Philippines** — PhilSys Card Number (PCN) (Pilipinas) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`pilipinas-philsys-card-number`](https://github.com/publicprojects-io/pilipinas-philsys-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

**Where to find it:** Printed on the front of the PhilID card and the ePhilID, and encoded in its signed QR code.

| | |
|---|---|
| Country | Philippines (Pilipinas), ISO 3166 code `PH` |
| Identifier | PhilSys Card Number (PCN) |
| Native name | PhilSys Card Number (PCN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:pilipinas-philsys-card-number-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>pilipinas-philsys-card-number-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.pilipinas_philsys_card_number`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.pilipinas_philsys_card_number.PilipinasPhilsysCardNumber

// A well-formed value passes.
PilipinasPhilsysCardNumber.validate("1234-5678-9012-3456") // null
PilipinasPhilsysCardNumber.isValid("1234-5678-9012-3456") // true

// A malformed value fails with the rule it broke.
PilipinasPhilsysCardNumber.validate("\u00a7234-5678-9012-3456") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.pilipinas_philsys_card_number.PilipinasPhilsysCardNumber
import io.publicprojects.pilipinas_philsys_card_number.ErrorKind
import io.publicprojects.pilipinas_philsys_card_number.IdentifierException
import kotlin.test.*

val typed = "1234-5678-9012-3456"
if (PilipinasPhilsysCardNumber.validate(typed) == null) {
    // Accept the value.
}
assertTrue(PilipinasPhilsysCardNumber.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.pilipinas_philsys_card_number.PilipinasPhilsysCardNumber
import io.publicprojects.pilipinas_philsys_card_number.ErrorKind
import io.publicprojects.pilipinas_philsys_card_number.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = PilipinasPhilsysCardNumber.validate("\u00a7234-5678-9012-3456")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.pilipinas_philsys_card_number.PilipinasPhilsysCardNumber
import io.publicprojects.pilipinas_philsys_card_number.ErrorKind
import io.publicprojects.pilipinas_philsys_card_number.IdentifierException
import kotlin.test.*

val id = PilipinasPhilsysCardNumber.parse("1234-5678-9012-3456")
assertEquals("1234567890123456", id.value)
assertEquals("stored 16 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.pilipinas_philsys_card_number.PilipinasPhilsysCardNumber
import io.publicprojects.pilipinas_philsys_card_number.ErrorKind
import io.publicprojects.pilipinas_philsys_card_number.IdentifierException
import kotlin.test.*

assertEquals("1234567890123456", PilipinasPhilsysCardNumber.compact("1234-5678-9012-3456"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.pilipinas_philsys_card_number.PilipinasPhilsysCardNumber
import io.publicprojects.pilipinas_philsys_card_number.ErrorKind
import io.publicprojects.pilipinas_philsys_card_number.IdentifierException
import kotlin.test.*

val inputs = listOf("1234-5678-9012-3456", "\u00a7234-5678-9012-3456", "")
val accepted = inputs.filter { PilipinasPhilsysCardNumber.isValid(it) }
assertEquals(listOf("1234-5678-9012-3456"), accepted)

val problems = inputs.mapNotNull { PilipinasPhilsysCardNumber.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.pilipinas_philsys_card_number.PilipinasPhilsysCardNumber
import io.publicprojects.pilipinas_philsys_card_number.ErrorKind
import io.publicprojects.pilipinas_philsys_card_number.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { PilipinasPhilsysCardNumber.parse("\u00a7234-5678-9012-3456") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(PilipinasPhilsysCardNumber.parseOrNull("\u00a7234-5678-9012-3456"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234-5678-9012-3456` | `null` |
| `123456789012` | `ErrorKind.LENGTH` |
| `§234-5678-9012-3456` | `ErrorKind.CHARACTERS` |

## Format

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

## Validation rules

Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234-5678-9012-3456` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123456789012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PilipinasPhilsysCardNumber.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `PilipinasPhilsysCardNumber.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `PilipinasPhilsysCardNumber.compact(value: String): String` | The normalized form that is validated and stored. |
| `PilipinasPhilsysCardNumber` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `PilipinasPhilsysCardNumber` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `pilipinas-philsys-card-number` for every input.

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

- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)
- [Specification](spec/index.md)
- Lily Design System `pilipinas-philsys-card-number-input` and `pilipinas-philsys-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
