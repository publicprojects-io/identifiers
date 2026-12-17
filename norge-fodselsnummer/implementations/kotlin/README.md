# norge-fodselsnummer-with-kotlin

Validate the **Birth Number / 11-digit Personal ID** of **Norway** — Fødselsnummer (Norge) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`norge-fodselsnummer`](https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

**Where to find it:** Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

| | |
|---|---|
| Country | Norway (Norge), ISO 3166 code `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:norge-fodselsnummer-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>norge-fodselsnummer-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.norge_fodselsnummer`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer

// A well-formed value passes.
NorgeFodselsnummer.validate("01010750160") // null
NorgeFodselsnummer.isValid("01010750160") // true

// A malformed value fails with the rule it broke.
NorgeFodselsnummer.validate("\u00a71010750160") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer
import io.publicprojects.norge_fodselsnummer.ErrorKind
import io.publicprojects.norge_fodselsnummer.IdentifierException
import kotlin.test.*

val typed = "01010750160"
if (NorgeFodselsnummer.validate(typed) == null) {
    // Accept the value.
}
assertTrue(NorgeFodselsnummer.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer
import io.publicprojects.norge_fodselsnummer.ErrorKind
import io.publicprojects.norge_fodselsnummer.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = NorgeFodselsnummer.validate("\u00a71010750160")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer
import io.publicprojects.norge_fodselsnummer.ErrorKind
import io.publicprojects.norge_fodselsnummer.IdentifierException
import kotlin.test.*

val id = NorgeFodselsnummer.parse("01010750160")
assertEquals("01010750160", id.value)
assertEquals("stored 11 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer
import io.publicprojects.norge_fodselsnummer.ErrorKind
import io.publicprojects.norge_fodselsnummer.IdentifierException
import kotlin.test.*

assertEquals("01010750160", NorgeFodselsnummer.compact("01010750160"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer
import io.publicprojects.norge_fodselsnummer.ErrorKind
import io.publicprojects.norge_fodselsnummer.IdentifierException
import kotlin.test.*

val inputs = listOf("01010750160", "\u00a71010750160", "")
val accepted = inputs.filter { NorgeFodselsnummer.isValid(it) }
assertEquals(listOf("01010750160"), accepted)

val problems = inputs.mapNotNull { NorgeFodselsnummer.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer
import io.publicprojects.norge_fodselsnummer.ErrorKind
import io.publicprojects.norge_fodselsnummer.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { NorgeFodselsnummer.parse("\u00a71010750160") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(NorgeFodselsnummer.parseOrNull("\u00a71010750160"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01010750160` | `null` |
| `0101851000` | `ErrorKind.LENGTH` |
| `0101851000x` | `ErrorKind.CHARACTERS` |
| `81010750160` | `ErrorKind.DATE` |
| `11010750160` | `ErrorKind.CHECKSUM` |
| `§1010750160` | `ErrorKind.CHARACTERS` |

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Validation rules

Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `0101851000x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `0101851000` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `81010750160` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `11010750160` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NorgeFodselsnummer.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `NorgeFodselsnummer.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `NorgeFodselsnummer.compact(value: String): String` | The normalized form that is validated and stored. |
| `NorgeFodselsnummer` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `NorgeFodselsnummer` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `norge-fodselsnummer` for every input.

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

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- [Specification](spec/index.md)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
