# belgique-numero-de-registre-national-with-kotlin

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:belgique-numero-de-registre-national-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>belgique-numero-de-registre-national-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.belgique_numero_de_registre_national`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational

// A well-formed value passes.
BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28") // null
BelgiqueNumeroDeRegistreNational.isValid("85.07.30-033.28") // true

// A malformed value fails with the rule it broke.
BelgiqueNumeroDeRegistreNational.validate("\u00a75.07.30-033.28") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException
import kotlin.test.*

val typed = "85.07.30-033.28"
if (BelgiqueNumeroDeRegistreNational.validate(typed) == null) {
    // Accept the value.
}
assertTrue(BelgiqueNumeroDeRegistreNational.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = BelgiqueNumeroDeRegistreNational.validate("\u00a75.07.30-033.28")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException
import kotlin.test.*

val id = BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28")
assertEquals("85073003328", id.value)
assertEquals("stored 11 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException
import kotlin.test.*

assertEquals("85073003328", BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException
import kotlin.test.*

val inputs = listOf("85.07.30-033.28", "\u00a75.07.30-033.28", "")
val accepted = inputs.filter { BelgiqueNumeroDeRegistreNational.isValid(it) }
assertEquals(listOf("85.07.30-033.28"), accepted)

val problems = inputs.mapNotNull { BelgiqueNumeroDeRegistreNational.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { BelgiqueNumeroDeRegistreNational.parse("\u00a75.07.30-033.28") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(BelgiqueNumeroDeRegistreNational.parseOrNull("\u00a75.07.30-033.28"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `null` |
| `85.07.30-033.29` | `ErrorKind.CHECKSUM` |
| `85.19.30-033.28` | `ErrorKind.DATE` |
| `85.07.32-033.28` | `ErrorKind.DATE` |
| `85.07.30-000.28` | `ErrorKind.STRUCTURE` |
| `85.07.30-033.2` | `ErrorKind.LENGTH` |
| `85.07.30-033.2x` | `ErrorKind.CHARACTERS` |
| `20.01.01-001.37` | `null` |
| `00.01.01-001.05` | `null` |
| `85.27.30-033.71` | `null` |
| `85.47.30-033.17` | `null` |
| `85.00.00-001.38` | `null` |
| `85.13.01-001.00` | `ErrorKind.DATE` |
| `85.07.30-000.61` | `ErrorKind.STRUCTURE` |
| `§5.07.30-033.28` | `ErrorKind.CHARACTERS` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BelgiqueNumeroDeRegistreNational.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `BelgiqueNumeroDeRegistreNational.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `BelgiqueNumeroDeRegistreNational.compact(value: String): String` | The normalized form that is validated and stored. |
| `BelgiqueNumeroDeRegistreNational` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `BelgiqueNumeroDeRegistreNational` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
