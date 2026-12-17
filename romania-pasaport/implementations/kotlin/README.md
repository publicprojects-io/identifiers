# romania-pasaport-with-kotlin

Validate the **National Passport Number** of **Romania** — Paşaport (România) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`romania-pasaport`](https://github.com/publicprojects-io/romania-pasaport/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight characters: positions 1 and 2 are letters [A-Z] and positions 3–8 are digits [0-9].

**Where to find it:** Romanian passport (Paşaport), printed on the data page.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | National Passport Number |
| Native name | Paşaport |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:romania-pasaport-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>romania-pasaport-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.romania_pasaport`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.romania_pasaport.RomaniaPasaport

// A well-formed value passes.
RomaniaPasaport.validate("AB123456") // null
RomaniaPasaport.isValid("AB123456") // true

// A malformed value fails with the rule it broke.
RomaniaPasaport.validate("\u00a7B123456") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.romania_pasaport.RomaniaPasaport
import io.publicprojects.romania_pasaport.ErrorKind
import io.publicprojects.romania_pasaport.IdentifierException
import kotlin.test.*

val typed = "AB123456"
if (RomaniaPasaport.validate(typed) == null) {
    // Accept the value.
}
assertTrue(RomaniaPasaport.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.romania_pasaport.RomaniaPasaport
import io.publicprojects.romania_pasaport.ErrorKind
import io.publicprojects.romania_pasaport.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = RomaniaPasaport.validate("\u00a7B123456")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.romania_pasaport.RomaniaPasaport
import io.publicprojects.romania_pasaport.ErrorKind
import io.publicprojects.romania_pasaport.IdentifierException
import kotlin.test.*

val id = RomaniaPasaport.parse("AB123456")
assertEquals("AB123456", id.value)
assertEquals("stored 8 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.romania_pasaport.RomaniaPasaport
import io.publicprojects.romania_pasaport.ErrorKind
import io.publicprojects.romania_pasaport.IdentifierException
import kotlin.test.*

assertEquals("AB123456", RomaniaPasaport.compact("AB123456"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.romania_pasaport.RomaniaPasaport
import io.publicprojects.romania_pasaport.ErrorKind
import io.publicprojects.romania_pasaport.IdentifierException
import kotlin.test.*

val inputs = listOf("AB123456", "\u00a7B123456", "")
val accepted = inputs.filter { RomaniaPasaport.isValid(it) }
assertEquals(listOf("AB123456"), accepted)

val problems = inputs.mapNotNull { RomaniaPasaport.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.romania_pasaport.RomaniaPasaport
import io.publicprojects.romania_pasaport.ErrorKind
import io.publicprojects.romania_pasaport.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { RomaniaPasaport.parse("\u00a7B123456") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(RomaniaPasaport.parseOrNull("\u00a7B123456"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB123456` | `null` |
| `AB12345` | `ErrorKind.LENGTH` |
| `0B123456` | `ErrorKind.STRUCTURE` |
| `§B123456` | `ErrorKind.CHARACTERS` |

## Format

8 characters: positions 1-2 [A-Z] and positions 3-8 [0-9].

## Validation rules

Two upper-case letters followed by six digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B123456` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `AB12345` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0B123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RomaniaPasaport.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `RomaniaPasaport.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `RomaniaPasaport.compact(value: String): String` | The normalized form that is validated and stored. |
| `RomaniaPasaport` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `RomaniaPasaport` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `romania-pasaport` for every input.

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

- [Romanian passport](https://en.wikipedia.org/wiki/Romanian_passport)
- [Specification](spec/index.md)
- Lily Design System `romania-pasaport-input` and `romania-pasaport-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
