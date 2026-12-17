# singapore-national-registration-identity-card-with-kotlin

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`singapore-national-registration-identity-card`](https://github.com/publicprojects-io/singapore-national-registration-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:singapore-national-registration-identity-card-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>singapore-national-registration-identity-card-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.singapore_national_registration_identity_card`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard

// A well-formed value passes.
SingaporeNationalRegistrationIdentityCard.validate("S1234567D") // null
SingaporeNationalRegistrationIdentityCard.isValid("S1234567D") // true

// A malformed value fails with the rule it broke.
SingaporeNationalRegistrationIdentityCard.validate("\u00a71234567D") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException
import kotlin.test.*

val typed = "S1234567D"
if (SingaporeNationalRegistrationIdentityCard.validate(typed) == null) {
    // Accept the value.
}
assertTrue(SingaporeNationalRegistrationIdentityCard.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = SingaporeNationalRegistrationIdentityCard.validate("\u00a71234567D")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException
import kotlin.test.*

val id = SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
assertEquals("S1234567D", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException
import kotlin.test.*

assertEquals("S1234567D", SingaporeNationalRegistrationIdentityCard.compact("S1234567D"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException
import kotlin.test.*

val inputs = listOf("S1234567D", "\u00a71234567D", "")
val accepted = inputs.filter { SingaporeNationalRegistrationIdentityCard.isValid(it) }
assertEquals(listOf("S1234567D"), accepted)

val problems = inputs.mapNotNull { SingaporeNationalRegistrationIdentityCard.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { SingaporeNationalRegistrationIdentityCard.parse("\u00a71234567D") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(SingaporeNationalRegistrationIdentityCard.parseOrNull("\u00a71234567D"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `S1234567D` | `null` |
| `T1234567J` | `null` |
| `F1234567N` | `null` |
| `G1234567X` | `null` |
| `S1234567` | `ErrorKind.LENGTH` |
| `01234567D` | `ErrorKind.STRUCTURE` |
| `F1234567D` | `ErrorKind.CHECKSUM` |
| `§1234567D` | `ErrorKind.CHARACTERS` |

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Validation rules

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567D` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `S1234567` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567D` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `F1234567D` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SingaporeNationalRegistrationIdentityCard.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `SingaporeNationalRegistrationIdentityCard.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `SingaporeNationalRegistrationIdentityCard.compact(value: String): String` | The normalized form that is validated and stored. |
| `SingaporeNationalRegistrationIdentityCard` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `SingaporeNationalRegistrationIdentityCard` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `singapore-national-registration-identity-card` for every input.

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

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
