# alba-community-health-index-with-kotlin

Validate the **Community Health Index (CHI) Number** of **Scotland** — Community Health Index (CHI) Number (Alba) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`alba-community-health-index`](https://github.com/publicprojects-io/alba-community-health-index/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check digit.

**Where to find it:** Printed on the NHS Scotland medical card, prescriptions, GP correspondence, hospital appointment letters, and the NHS Inform patient portal.

| | |
|---|---|
| Country | Scotland (Alba), ISO 3166 code `GB-SCT` |
| Identifier | Community Health Index (CHI) Number |
| Native name | Community Health Index (CHI) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:alba-community-health-index-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>alba-community-health-index-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.alba_community_health_index`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex

// A well-formed value passes.
AlbaCommunityHealthIndex.validate("010180 1238") // null
AlbaCommunityHealthIndex.isValid("010180 1238") // true

// A malformed value fails with the rule it broke.
AlbaCommunityHealthIndex.validate("\u00a710180 1238") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex
import io.publicprojects.alba_community_health_index.ErrorKind
import io.publicprojects.alba_community_health_index.IdentifierException
import kotlin.test.*

val typed = "010180 1238"
if (AlbaCommunityHealthIndex.validate(typed) == null) {
    // Accept the value.
}
assertTrue(AlbaCommunityHealthIndex.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex
import io.publicprojects.alba_community_health_index.ErrorKind
import io.publicprojects.alba_community_health_index.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = AlbaCommunityHealthIndex.validate("\u00a710180 1238")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex
import io.publicprojects.alba_community_health_index.ErrorKind
import io.publicprojects.alba_community_health_index.IdentifierException
import kotlin.test.*

val id = AlbaCommunityHealthIndex.parse("010180 1238")
assertEquals("0101801238", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex
import io.publicprojects.alba_community_health_index.ErrorKind
import io.publicprojects.alba_community_health_index.IdentifierException
import kotlin.test.*

assertEquals("0101801238", AlbaCommunityHealthIndex.compact("010180 1238"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex
import io.publicprojects.alba_community_health_index.ErrorKind
import io.publicprojects.alba_community_health_index.IdentifierException
import kotlin.test.*

val inputs = listOf("010180 1238", "\u00a710180 1238", "")
val accepted = inputs.filter { AlbaCommunityHealthIndex.isValid(it) }
assertEquals(listOf("010180 1238"), accepted)

val problems = inputs.mapNotNull { AlbaCommunityHealthIndex.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex
import io.publicprojects.alba_community_health_index.ErrorKind
import io.publicprojects.alba_community_health_index.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { AlbaCommunityHealthIndex.parse("\u00a710180 1238") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(AlbaCommunityHealthIndex.parseOrNull("\u00a710180 1238"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `010180 1238` | `null` |
| `0101801239` | `ErrorKind.CHECKSUM` |
| `3201801238` | `ErrorKind.DATE` |
| `010101001` | `ErrorKind.LENGTH` |
| `§10180 1238` | `ErrorKind.CHARACTERS` |

## Format

10 digits encoding date of birth (DDMMYY) + two random digits + a sex digit (odd male, even female) + a Modulus-11 check digit.

## Validation rules

Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights 10 down to 2, the same check as the NHS number; a check of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§10180 1238` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `010101001` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `3201801238` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101801239` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AlbaCommunityHealthIndex.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `AlbaCommunityHealthIndex.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `AlbaCommunityHealthIndex.compact(value: String): String` | The normalized form that is validated and stored. |
| `AlbaCommunityHealthIndex` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `AlbaCommunityHealthIndex` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `alba-community-health-index` for every input.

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

- [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)
- [Specification](spec/index.md)
- Lily Design System `alba-community-health-index-input` and `alba-community-health-index-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
