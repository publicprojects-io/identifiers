# ecuador-cedula-de-identidad-with-kotlin

Validate the **Identity Card Number** of **Ecuador** — Cédula de Identidad (Ecuador) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

| | |
|---|---|
| Country | Ecuador, ISO 3166 code `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:ecuador-cedula-de-identidad-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>ecuador-cedula-de-identidad-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.ecuador_cedula_de_identidad`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.ecuador_cedula_de_identidad.EcuadorCedulaDeIdentidad

// A well-formed value passes.
EcuadorCedulaDeIdentidad.validate("1710034065") // null
EcuadorCedulaDeIdentidad.isValid("1710034065") // true

// A malformed value fails with the rule it broke.
EcuadorCedulaDeIdentidad.validate("\u00a7710034065") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.ecuador_cedula_de_identidad.EcuadorCedulaDeIdentidad
import io.publicprojects.ecuador_cedula_de_identidad.ErrorKind
import io.publicprojects.ecuador_cedula_de_identidad.IdentifierException
import kotlin.test.*

val typed = "1710034065"
if (EcuadorCedulaDeIdentidad.validate(typed) == null) {
    // Accept the value.
}
assertTrue(EcuadorCedulaDeIdentidad.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.ecuador_cedula_de_identidad.EcuadorCedulaDeIdentidad
import io.publicprojects.ecuador_cedula_de_identidad.ErrorKind
import io.publicprojects.ecuador_cedula_de_identidad.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = EcuadorCedulaDeIdentidad.validate("\u00a7710034065")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.ecuador_cedula_de_identidad.EcuadorCedulaDeIdentidad
import io.publicprojects.ecuador_cedula_de_identidad.ErrorKind
import io.publicprojects.ecuador_cedula_de_identidad.IdentifierException
import kotlin.test.*

val id = EcuadorCedulaDeIdentidad.parse("1710034065")
assertEquals("1710034065", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.ecuador_cedula_de_identidad.EcuadorCedulaDeIdentidad
import io.publicprojects.ecuador_cedula_de_identidad.ErrorKind
import io.publicprojects.ecuador_cedula_de_identidad.IdentifierException
import kotlin.test.*

assertEquals("1710034065", EcuadorCedulaDeIdentidad.compact("1710034065"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.ecuador_cedula_de_identidad.EcuadorCedulaDeIdentidad
import io.publicprojects.ecuador_cedula_de_identidad.ErrorKind
import io.publicprojects.ecuador_cedula_de_identidad.IdentifierException
import kotlin.test.*

val inputs = listOf("1710034065", "\u00a7710034065", "")
val accepted = inputs.filter { EcuadorCedulaDeIdentidad.isValid(it) }
assertEquals(listOf("1710034065"), accepted)

val problems = inputs.mapNotNull { EcuadorCedulaDeIdentidad.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.ecuador_cedula_de_identidad.EcuadorCedulaDeIdentidad
import io.publicprojects.ecuador_cedula_de_identidad.ErrorKind
import io.publicprojects.ecuador_cedula_de_identidad.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { EcuadorCedulaDeIdentidad.parse("\u00a7710034065") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(EcuadorCedulaDeIdentidad.parseOrNull("\u00a7710034065"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1710034065` | `null` |
| `1710034066` | `ErrorKind.CHECKSUM` |
| `9910034065` | `ErrorKind.STRUCTURE` |
| `1760034065` | `ErrorKind.STRUCTURE` |
| `171003406` | `ErrorKind.LENGTH` |
| `171003406x` | `ErrorKind.CHARACTERS` |
| `3010034068` | `null` |
| `2510034065` | `ErrorKind.STRUCTURE` |
| `§710034065` | `ErrorKind.CHARACTERS` |

## Format

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

## Validation rules

Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `171003406x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `171003406` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `9910034065` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1710034066` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EcuadorCedulaDeIdentidad.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `EcuadorCedulaDeIdentidad.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `EcuadorCedulaDeIdentidad.compact(value: String): String` | The normalized form that is validated and stored. |
| `EcuadorCedulaDeIdentidad` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `EcuadorCedulaDeIdentidad` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `ecuador-cedula-de-identidad` for every input.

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

- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)
- [Specification](spec/index.md)
- Lily Design System `ecuador-cedula-de-identidad-input` and `ecuador-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
