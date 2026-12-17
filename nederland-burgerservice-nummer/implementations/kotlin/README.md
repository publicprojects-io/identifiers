# nederland-burgerservice-nummer-with-kotlin

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`nederland-burgerservice-nummer`](https://github.com/publicprojects-io/nederland-burgerservice-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:nederland-burgerservice-nummer-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>nederland-burgerservice-nummer-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.nederland_burgerservice_nummer`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer

// A well-formed value passes.
NederlandBurgerserviceNummer.validate("111222333") // null
NederlandBurgerserviceNummer.isValid("111222333") // true

// A malformed value fails with the rule it broke.
NederlandBurgerserviceNummer.validate("\u00a711222333") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException
import kotlin.test.*

val typed = "111222333"
if (NederlandBurgerserviceNummer.validate(typed) == null) {
    // Accept the value.
}
assertTrue(NederlandBurgerserviceNummer.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = NederlandBurgerserviceNummer.validate("\u00a711222333")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException
import kotlin.test.*

val id = NederlandBurgerserviceNummer.parse("111222333")
assertEquals("111222333", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException
import kotlin.test.*

assertEquals("111222333", NederlandBurgerserviceNummer.compact("111222333"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException
import kotlin.test.*

val inputs = listOf("111222333", "\u00a711222333", "")
val accepted = inputs.filter { NederlandBurgerserviceNummer.isValid(it) }
assertEquals(listOf("111222333"), accepted)

val problems = inputs.mapNotNull { NederlandBurgerserviceNummer.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { NederlandBurgerserviceNummer.parse("\u00a711222333") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(NederlandBurgerserviceNummer.parseOrNull("\u00a711222333"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111222333` | `null` |
| `111222334` | `ErrorKind.CHECKSUM` |
| `000000000` | `ErrorKind.CHECKSUM` |
| `11122233` | `ErrorKind.LENGTH` |
| `11122233a` | `ErrorKind.CHARACTERS` |
| `§11222333` | `ErrorKind.CHARACTERS` |

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Validation rules

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11122233a` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `11122233` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `111222334` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NederlandBurgerserviceNummer.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `NederlandBurgerserviceNummer.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `NederlandBurgerserviceNummer.compact(value: String): String` | The normalized form that is validated and stored. |
| `NederlandBurgerserviceNummer` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `NederlandBurgerserviceNummer` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `nederland-burgerservice-nummer` for every input.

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

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- [Specification](spec/index.md)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
