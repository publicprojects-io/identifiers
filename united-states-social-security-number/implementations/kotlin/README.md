# united-states-social-security-number-with-kotlin

Validate the **Social Security Number (SSN)** of **United States** in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:united-states-social-security-number-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>united-states-social-security-number-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.united_states_social_security_number`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber

// A well-formed value passes.
UnitedStatesSocialSecurityNumber.validate("123-45-6789") // null
UnitedStatesSocialSecurityNumber.isValid("123-45-6789") // true

// A malformed value fails with the rule it broke.
UnitedStatesSocialSecurityNumber.validate("\u00a723-45-6789") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber
import io.publicprojects.united_states_social_security_number.ErrorKind
import io.publicprojects.united_states_social_security_number.IdentifierException
import kotlin.test.*

val typed = "123-45-6789"
if (UnitedStatesSocialSecurityNumber.validate(typed) == null) {
    // Accept the value.
}
assertTrue(UnitedStatesSocialSecurityNumber.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber
import io.publicprojects.united_states_social_security_number.ErrorKind
import io.publicprojects.united_states_social_security_number.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = UnitedStatesSocialSecurityNumber.validate("\u00a723-45-6789")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber
import io.publicprojects.united_states_social_security_number.ErrorKind
import io.publicprojects.united_states_social_security_number.IdentifierException
import kotlin.test.*

val id = UnitedStatesSocialSecurityNumber.parse("123-45-6789")
assertEquals("123456789", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber
import io.publicprojects.united_states_social_security_number.ErrorKind
import io.publicprojects.united_states_social_security_number.IdentifierException
import kotlin.test.*

assertEquals("123456789", UnitedStatesSocialSecurityNumber.compact("123-45-6789"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber
import io.publicprojects.united_states_social_security_number.ErrorKind
import io.publicprojects.united_states_social_security_number.IdentifierException
import kotlin.test.*

val inputs = listOf("123-45-6789", "\u00a723-45-6789", "")
val accepted = inputs.filter { UnitedStatesSocialSecurityNumber.isValid(it) }
assertEquals(listOf("123-45-6789"), accepted)

val problems = inputs.mapNotNull { UnitedStatesSocialSecurityNumber.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber
import io.publicprojects.united_states_social_security_number.ErrorKind
import io.publicprojects.united_states_social_security_number.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { UnitedStatesSocialSecurityNumber.parse("\u00a723-45-6789") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(UnitedStatesSocialSecurityNumber.parseOrNull("\u00a723-45-6789"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-45-6789` | `null` |
| `899-99-9999` | `null` |
| `000-12-3456` | `ErrorKind.STRUCTURE` |
| `666-12-3456` | `ErrorKind.STRUCTURE` |
| `900-12-3456` | `ErrorKind.STRUCTURE` |
| `123-00-6789` | `ErrorKind.STRUCTURE` |
| `123-45-0000` | `ErrorKind.STRUCTURE` |
| `123-45-678` | `ErrorKind.LENGTH` |
| `123-45-678x` | `ErrorKind.CHARACTERS` |
| `000-45-6789` | `ErrorKind.STRUCTURE` |
| `666-45-6789` | `ErrorKind.STRUCTURE` |
| `900-45-6789` | `ErrorKind.STRUCTURE` |
| `§23-45-6789` | `ErrorKind.CHARACTERS` |

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123-45-678` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedStatesSocialSecurityNumber.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `UnitedStatesSocialSecurityNumber.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `UnitedStatesSocialSecurityNumber.compact(value: String): String` | The normalized form that is validated and stored. |
| `UnitedStatesSocialSecurityNumber` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `UnitedStatesSocialSecurityNumber` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `united-states-social-security-number` for every input.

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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
