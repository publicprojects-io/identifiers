# indonesia-nomor-induk-kependudukan-with-kotlin

Validate the **Population Identification Number (NIK)** of **Indonesia** — Nomor Induk Kependudukan (NIK) (Indonesia) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`indonesia-nomor-induk-kependudukan`](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

**Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

| | |
|---|---|
| Country | Indonesia, ISO 3166 code `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:indonesia-nomor-induk-kependudukan-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>indonesia-nomor-induk-kependudukan-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.indonesia_nomor_induk_kependudukan`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan

// A well-formed value passes.
IndonesiaNomorIndukKependudukan.validate("3171 0145 0180 0001") // null
IndonesiaNomorIndukKependudukan.isValid("3171 0145 0180 0001") // true

// A malformed value fails with the rule it broke.
IndonesiaNomorIndukKependudukan.validate("\u00a7171 0145 0180 0001") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan
import io.publicprojects.indonesia_nomor_induk_kependudukan.ErrorKind
import io.publicprojects.indonesia_nomor_induk_kependudukan.IdentifierException
import kotlin.test.*

val typed = "3171 0145 0180 0001"
if (IndonesiaNomorIndukKependudukan.validate(typed) == null) {
    // Accept the value.
}
assertTrue(IndonesiaNomorIndukKependudukan.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan
import io.publicprojects.indonesia_nomor_induk_kependudukan.ErrorKind
import io.publicprojects.indonesia_nomor_induk_kependudukan.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = IndonesiaNomorIndukKependudukan.validate("\u00a7171 0145 0180 0001")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan
import io.publicprojects.indonesia_nomor_induk_kependudukan.ErrorKind
import io.publicprojects.indonesia_nomor_induk_kependudukan.IdentifierException
import kotlin.test.*

val id = IndonesiaNomorIndukKependudukan.parse("3171 0145 0180 0001")
assertEquals("3171014501800001", id.value)
assertEquals("stored 16 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan
import io.publicprojects.indonesia_nomor_induk_kependudukan.ErrorKind
import io.publicprojects.indonesia_nomor_induk_kependudukan.IdentifierException
import kotlin.test.*

assertEquals("3171014501800001", IndonesiaNomorIndukKependudukan.compact("3171 0145 0180 0001"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan
import io.publicprojects.indonesia_nomor_induk_kependudukan.ErrorKind
import io.publicprojects.indonesia_nomor_induk_kependudukan.IdentifierException
import kotlin.test.*

val inputs = listOf("3171 0145 0180 0001", "\u00a7171 0145 0180 0001", "")
val accepted = inputs.filter { IndonesiaNomorIndukKependudukan.isValid(it) }
assertEquals(listOf("3171 0145 0180 0001"), accepted)

val problems = inputs.mapNotNull { IndonesiaNomorIndukKependudukan.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan
import io.publicprojects.indonesia_nomor_induk_kependudukan.ErrorKind
import io.publicprojects.indonesia_nomor_induk_kependudukan.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { IndonesiaNomorIndukKependudukan.parse("\u00a7171 0145 0180 0001") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(IndonesiaNomorIndukKependudukan.parseOrNull("\u00a7171 0145 0180 0001"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3171 0145 0180 0001` | `null` |
| `3171010110800001` | `null` |
| `3171015110800001` | `null` |
| `3171013110800001` | `null` |
| `3171011113800001` | `ErrorKind.DATE` |
| `317101011080000` | `ErrorKind.LENGTH` |
| `0071014501800001` | `ErrorKind.STRUCTURE` |
| `§171 0145 0180 0001` | `ErrorKind.CHARACTERS` |

## Format

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

## Validation rules

Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§171 0145 0180 0001` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `317101011080000` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0071014501800001` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `3171011113800001` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `IndonesiaNomorIndukKependudukan.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `IndonesiaNomorIndukKependudukan.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `IndonesiaNomorIndukKependudukan.compact(value: String): String` | The normalized form that is validated and stored. |
| `IndonesiaNomorIndukKependudukan` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `IndonesiaNomorIndukKependudukan` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `indonesia-nomor-induk-kependudukan` for every input.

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

- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)
- [Specification](spec/index.md)
- Lily Design System `indonesia-nomor-induk-kependudukan-input` and `indonesia-nomor-induk-kependudukan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
