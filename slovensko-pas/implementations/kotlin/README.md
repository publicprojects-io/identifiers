# slovensko-pas-with-kotlin

Validate the **National Passport Number** of **Slovakia** — Cestovný pas (Slovensko) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`slovensko-pas`](https://github.com/publicprojects-io/slovensko-pas/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

**Where to find it:** Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:slovensko-pas-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>slovensko-pas-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.slovensko_pas`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.slovensko_pas.SlovenskoPas

// A well-formed value passes.
SlovenskoPas.validate("AB1234567") // null
SlovenskoPas.isValid("AB1234567") // true

// A malformed value fails with the rule it broke.
SlovenskoPas.validate("\u00a7B1234567") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.slovensko_pas.SlovenskoPas
import io.publicprojects.slovensko_pas.ErrorKind
import io.publicprojects.slovensko_pas.IdentifierException
import kotlin.test.*

val typed = "AB1234567"
if (SlovenskoPas.validate(typed) == null) {
    // Accept the value.
}
assertTrue(SlovenskoPas.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.slovensko_pas.SlovenskoPas
import io.publicprojects.slovensko_pas.ErrorKind
import io.publicprojects.slovensko_pas.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = SlovenskoPas.validate("\u00a7B1234567")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.slovensko_pas.SlovenskoPas
import io.publicprojects.slovensko_pas.ErrorKind
import io.publicprojects.slovensko_pas.IdentifierException
import kotlin.test.*

val id = SlovenskoPas.parse("AB1234567")
assertEquals("AB1234567", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.slovensko_pas.SlovenskoPas
import io.publicprojects.slovensko_pas.ErrorKind
import io.publicprojects.slovensko_pas.IdentifierException
import kotlin.test.*

assertEquals("AB1234567", SlovenskoPas.compact("AB1234567"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.slovensko_pas.SlovenskoPas
import io.publicprojects.slovensko_pas.ErrorKind
import io.publicprojects.slovensko_pas.IdentifierException
import kotlin.test.*

val inputs = listOf("AB1234567", "\u00a7B1234567", "")
val accepted = inputs.filter { SlovenskoPas.isValid(it) }
assertEquals(listOf("AB1234567"), accepted)

val problems = inputs.mapNotNull { SlovenskoPas.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.slovensko_pas.SlovenskoPas
import io.publicprojects.slovensko_pas.ErrorKind
import io.publicprojects.slovensko_pas.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { SlovenskoPas.parse("\u00a7B1234567") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(SlovenskoPas.parseOrNull("\u00a7B1234567"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB1234567` | `null` |
| `AB123456` | `ErrorKind.LENGTH` |
| `0B1234567` | `ErrorKind.STRUCTURE` |
| `§B1234567` | `ErrorKind.CHARACTERS` |

## Format

9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

## Validation rules

Two upper-case letters followed by seven digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B1234567` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `AB123456` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0B1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SlovenskoPas.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `SlovenskoPas.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `SlovenskoPas.compact(value: String): String` | The normalized form that is validated and stored. |
| `SlovenskoPas` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `SlovenskoPas` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `slovensko-pas` for every input.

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

- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)
- [Specification](spec/index.md)
- Lily Design System `slovensko-pas-input` and `slovensko-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
