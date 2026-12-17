# prathet-thai-lek-prajam-tua-prachachon-with-kotlin

Validate the **National Identification Number** of **Thailand** — เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) (ประเทศไทย (Prathet Thai)) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`prathet-thai-lek-prajam-tua-prachachon`](https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

**Where to find it:** Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

| | |
|---|---|
| Country | Thailand (ประเทศไทย (Prathet Thai)), ISO 3166 code `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:prathet-thai-lek-prajam-tua-prachachon-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>prathet-thai-lek-prajam-tua-prachachon-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.prathet_thai_lek_prajam_tua_prachachon`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.PrathetThaiLekPrajamTuaPrachachon

// A well-formed value passes.
PrathetThaiLekPrajamTuaPrachachon.validate("1-1017-00203-51-4") // null
PrathetThaiLekPrajamTuaPrachachon.isValid("1-1017-00203-51-4") // true

// A malformed value fails with the rule it broke.
PrathetThaiLekPrajamTuaPrachachon.validate("\u00a7-1017-00203-51-4") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.PrathetThaiLekPrajamTuaPrachachon
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.ErrorKind
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.IdentifierException
import kotlin.test.*

val typed = "1-1017-00203-51-4"
if (PrathetThaiLekPrajamTuaPrachachon.validate(typed) == null) {
    // Accept the value.
}
assertTrue(PrathetThaiLekPrajamTuaPrachachon.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.PrathetThaiLekPrajamTuaPrachachon
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.ErrorKind
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = PrathetThaiLekPrajamTuaPrachachon.validate("\u00a7-1017-00203-51-4")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.PrathetThaiLekPrajamTuaPrachachon
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.ErrorKind
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.IdentifierException
import kotlin.test.*

val id = PrathetThaiLekPrajamTuaPrachachon.parse("1-1017-00203-51-4")
assertEquals("1101700203514", id.value)
assertEquals("stored 13 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.PrathetThaiLekPrajamTuaPrachachon
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.ErrorKind
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.IdentifierException
import kotlin.test.*

assertEquals("1101700203514", PrathetThaiLekPrajamTuaPrachachon.compact("1-1017-00203-51-4"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.PrathetThaiLekPrajamTuaPrachachon
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.ErrorKind
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.IdentifierException
import kotlin.test.*

val inputs = listOf("1-1017-00203-51-4", "\u00a7-1017-00203-51-4", "")
val accepted = inputs.filter { PrathetThaiLekPrajamTuaPrachachon.isValid(it) }
assertEquals(listOf("1-1017-00203-51-4"), accepted)

val problems = inputs.mapNotNull { PrathetThaiLekPrajamTuaPrachachon.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.PrathetThaiLekPrajamTuaPrachachon
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.ErrorKind
import io.publicprojects.prathet_thai_lek_prajam_tua_prachachon.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { PrathetThaiLekPrajamTuaPrachachon.parse("\u00a7-1017-00203-51-4") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(PrathetThaiLekPrajamTuaPrachachon.parseOrNull("\u00a7-1017-00203-51-4"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1-1017-00203-51-4` | `null` |
| `1-1017-00207-03-0` | `null` |
| `1-1017-00207-03` | `ErrorKind.LENGTH` |
| `0101700203514` | `ErrorKind.CHECKSUM` |
| `§-1017-00203-51-4` | `ErrorKind.CHARACTERS` |

## Format

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Validation rules

Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-1017-00203-51-4` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1-1017-00207-03` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101700203514` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PrathetThaiLekPrajamTuaPrachachon.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `PrathetThaiLekPrajamTuaPrachachon.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `PrathetThaiLekPrajamTuaPrachachon.compact(value: String): String` | The normalized form that is validated and stored. |
| `PrathetThaiLekPrajamTuaPrachachon` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `PrathetThaiLekPrajamTuaPrachachon` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `prathet-thai-lek-prajam-tua-prachachon` for every input.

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

- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)
- [Specification](spec/index.md)
- Lily Design System `prathet-thai-lek-prajam-tua-prachachon-input` and `prathet-thai-lek-prajam-tua-prachachon-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
