# south-africa-identity-number-with-kotlin

Validate the **South African Identity Number** of **South Africa** in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`south-africa-identity-number`](https://github.com/publicprojects-io/south-africa-identity-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

**Where to find it:** Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

| | |
|---|---|
| Country | South Africa, ISO 3166 code `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:south-africa-identity-number-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>south-africa-identity-number-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.south_africa_identity_number`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber

// A well-formed value passes.
SouthAfricaIdentityNumber.validate("8001015009087") // null
SouthAfricaIdentityNumber.isValid("8001015009087") // true

// A malformed value fails with the rule it broke.
SouthAfricaIdentityNumber.validate("\u00a7001015009087") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber
import io.publicprojects.south_africa_identity_number.ErrorKind
import io.publicprojects.south_africa_identity_number.IdentifierException
import kotlin.test.*

val typed = "8001015009087"
if (SouthAfricaIdentityNumber.validate(typed) == null) {
    // Accept the value.
}
assertTrue(SouthAfricaIdentityNumber.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber
import io.publicprojects.south_africa_identity_number.ErrorKind
import io.publicprojects.south_africa_identity_number.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = SouthAfricaIdentityNumber.validate("\u00a7001015009087")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber
import io.publicprojects.south_africa_identity_number.ErrorKind
import io.publicprojects.south_africa_identity_number.IdentifierException
import kotlin.test.*

val id = SouthAfricaIdentityNumber.parse("8001015009087")
assertEquals("8001015009087", id.value)
assertEquals("stored 13 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber
import io.publicprojects.south_africa_identity_number.ErrorKind
import io.publicprojects.south_africa_identity_number.IdentifierException
import kotlin.test.*

assertEquals("8001015009087", SouthAfricaIdentityNumber.compact("8001015009087"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber
import io.publicprojects.south_africa_identity_number.ErrorKind
import io.publicprojects.south_africa_identity_number.IdentifierException
import kotlin.test.*

val inputs = listOf("8001015009087", "\u00a7001015009087", "")
val accepted = inputs.filter { SouthAfricaIdentityNumber.isValid(it) }
assertEquals(listOf("8001015009087"), accepted)

val problems = inputs.mapNotNull { SouthAfricaIdentityNumber.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber
import io.publicprojects.south_africa_identity_number.ErrorKind
import io.publicprojects.south_africa_identity_number.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { SouthAfricaIdentityNumber.parse("\u00a7001015009087") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(SouthAfricaIdentityNumber.parseOrNull("\u00a7001015009087"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8001015009087` | `null` |
| `8001015009086` | `ErrorKind.CHECKSUM` |
| `8013015009087` | `ErrorKind.DATE` |
| `800101500908` | `ErrorKind.LENGTH` |
| `800101500908x` | `ErrorKind.CHARACTERS` |
| `8001015009287` | `ErrorKind.STRUCTURE` |
| `§001015009087` | `ErrorKind.CHARACTERS` |

## Format

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit, and a Luhn check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101500908x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `800101500908` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `8013015009087` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `8001015009287` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8001015009086` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SouthAfricaIdentityNumber.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `SouthAfricaIdentityNumber.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `SouthAfricaIdentityNumber.compact(value: String): String` | The normalized form that is validated and stored. |
| `SouthAfricaIdentityNumber` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `SouthAfricaIdentityNumber` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `south-africa-identity-number` for every input.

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

- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)
- [Specification](spec/index.md)
- Lily Design System `south-africa-identity-number-input` and `south-africa-identity-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
