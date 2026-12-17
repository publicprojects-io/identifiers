# united-kingdom-national-insurance-number-with-kotlin

Validate the **National Insurance Number (NINO)** of **United Kingdom** in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:united-kingdom-national-insurance-number-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>united-kingdom-national-insurance-number-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.united_kingdom_national_insurance_number`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber

// A well-formed value passes.
UnitedKingdomNationalInsuranceNumber.validate("AB 12 34 56 C") // null
UnitedKingdomNationalInsuranceNumber.isValid("AB 12 34 56 C") // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalInsuranceNumber.validate("\u00a7B 12 34 56 C") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException
import kotlin.test.*

val typed = "AB 12 34 56 C"
if (UnitedKingdomNationalInsuranceNumber.validate(typed) == null) {
    // Accept the value.
}
assertTrue(UnitedKingdomNationalInsuranceNumber.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = UnitedKingdomNationalInsuranceNumber.validate("\u00a7B 12 34 56 C")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException
import kotlin.test.*

val id = UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C")
assertEquals("AB123456C", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException
import kotlin.test.*

assertEquals("AB123456C", UnitedKingdomNationalInsuranceNumber.compact("AB 12 34 56 C"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException
import kotlin.test.*

val inputs = listOf("AB 12 34 56 C", "\u00a7B 12 34 56 C", "")
val accepted = inputs.filter { UnitedKingdomNationalInsuranceNumber.isValid(it) }
assertEquals(listOf("AB 12 34 56 C"), accepted)

val problems = inputs.mapNotNull { UnitedKingdomNationalInsuranceNumber.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { UnitedKingdomNationalInsuranceNumber.parse("\u00a7B 12 34 56 C") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(UnitedKingdomNationalInsuranceNumber.parseOrNull("\u00a7B 12 34 56 C"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `null` |
| `JG103759A` | `null` |
| `DA123456C` | `ErrorKind.STRUCTURE` |
| `AO123456C` | `ErrorKind.STRUCTURE` |
| `BG123456C` | `ErrorKind.STRUCTURE` |
| `ZZ123456C` | `ErrorKind.STRUCTURE` |
| `AB123456E` | `ErrorKind.STRUCTURE` |
| `AB12345C` | `ErrorKind.LENGTH` |
| `AB123456A` | `null` |
| `§B 12 34 56 C` | `ErrorKind.CHARACTERS` |

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `AB12345C` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalInsuranceNumber.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `UnitedKingdomNationalInsuranceNumber.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalInsuranceNumber.compact(value: String): String` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalInsuranceNumber` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `UnitedKingdomNationalInsuranceNumber` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-insurance-number` for every input.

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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
