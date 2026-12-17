# magyarorszag-taj-szam-with-kotlin

Validate the **Social Security Identification Sign (TAJ)** of **Hungary** — Társadalombiztosítási Azonosító Jel (TAJ) (Magyarország) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`magyarorszag-taj-szam`](https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

**Where to find it:** Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

| | |
|---|---|
| Country | Hungary (Magyarország), ISO 3166 code `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:magyarorszag-taj-szam-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>magyarorszag-taj-szam-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.magyarorszag_taj_szam`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam

// A well-formed value passes.
MagyarorszagTajSzam.validate("111 111 110") // null
MagyarorszagTajSzam.isValid("111 111 110") // true

// A malformed value fails with the rule it broke.
MagyarorszagTajSzam.validate("\u00a711 111 110") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam
import io.publicprojects.magyarorszag_taj_szam.ErrorKind
import io.publicprojects.magyarorszag_taj_szam.IdentifierException
import kotlin.test.*

val typed = "111 111 110"
if (MagyarorszagTajSzam.validate(typed) == null) {
    // Accept the value.
}
assertTrue(MagyarorszagTajSzam.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam
import io.publicprojects.magyarorszag_taj_szam.ErrorKind
import io.publicprojects.magyarorszag_taj_szam.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = MagyarorszagTajSzam.validate("\u00a711 111 110")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam
import io.publicprojects.magyarorszag_taj_szam.ErrorKind
import io.publicprojects.magyarorszag_taj_szam.IdentifierException
import kotlin.test.*

val id = MagyarorszagTajSzam.parse("111 111 110")
assertEquals("111111110", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam
import io.publicprojects.magyarorszag_taj_szam.ErrorKind
import io.publicprojects.magyarorszag_taj_szam.IdentifierException
import kotlin.test.*

assertEquals("111111110", MagyarorszagTajSzam.compact("111 111 110"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam
import io.publicprojects.magyarorszag_taj_szam.ErrorKind
import io.publicprojects.magyarorszag_taj_szam.IdentifierException
import kotlin.test.*

val inputs = listOf("111 111 110", "\u00a711 111 110", "")
val accepted = inputs.filter { MagyarorszagTajSzam.isValid(it) }
assertEquals(listOf("111 111 110"), accepted)

val problems = inputs.mapNotNull { MagyarorszagTajSzam.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam
import io.publicprojects.magyarorszag_taj_szam.ErrorKind
import io.publicprojects.magyarorszag_taj_szam.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { MagyarorszagTajSzam.parse("\u00a711 111 110") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(MagyarorszagTajSzam.parseOrNull("\u00a711 111 110"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111 111 110` | `null` |
| `123 456 788` | `null` |
| `123 456 789` | `ErrorKind.CHECKSUM` |
| `123 456 78` | `ErrorKind.LENGTH` |
| `123 456 78x` | `ErrorKind.CHARACTERS` |
| `111 111 111` | `ErrorKind.CHECKSUM` |
| `§11 111 110` | `ErrorKind.CHARACTERS` |

## Format

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Validation rules

Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123 456 78` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `MagyarorszagTajSzam.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `MagyarorszagTajSzam.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `MagyarorszagTajSzam.compact(value: String): String` | The normalized form that is validated and stored. |
| `MagyarorszagTajSzam` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `MagyarorszagTajSzam` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `magyarorszag-taj-szam` for every input.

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

- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)
- [Specification](spec/index.md)
- Lily Design System `magyarorszag-taj-szam-input` and `magyarorszag-taj-szam-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
