# guatemala-codigo-unico-de-identificacion-with-kotlin

Validate the **Unique Identification Code (CUI)** of **Guatemala** — Código Único de Identificación (CUI) (Guatemala) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`guatemala-codigo-unico-de-identificacion`](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

**Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI) issued by RENAP, and given at birth registration.

| | |
|---|---|
| Country | Guatemala, ISO 3166 code `GT` |
| Identifier | Unique Identification Code (CUI) |
| Native name | Código Único de Identificación (CUI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:guatemala-codigo-unico-de-identificacion-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>guatemala-codigo-unico-de-identificacion-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.guatemala_codigo_unico_de_identificacion`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion

// A well-formed value passes.
GuatemalaCodigoUnicoDeIdentificacion.validate("2643 13860 0101") // null
GuatemalaCodigoUnicoDeIdentificacion.isValid("2643 13860 0101") // true

// A malformed value fails with the rule it broke.
GuatemalaCodigoUnicoDeIdentificacion.validate("\u00a7643 13860 0101") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException
import kotlin.test.*

val typed = "2643 13860 0101"
if (GuatemalaCodigoUnicoDeIdentificacion.validate(typed) == null) {
    // Accept the value.
}
assertTrue(GuatemalaCodigoUnicoDeIdentificacion.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = GuatemalaCodigoUnicoDeIdentificacion.validate("\u00a7643 13860 0101")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException
import kotlin.test.*

val id = GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101")
assertEquals("2643138600101", id.value)
assertEquals("stored 13 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException
import kotlin.test.*

assertEquals("2643138600101", GuatemalaCodigoUnicoDeIdentificacion.compact("2643 13860 0101"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException
import kotlin.test.*

val inputs = listOf("2643 13860 0101", "\u00a7643 13860 0101", "")
val accepted = inputs.filter { GuatemalaCodigoUnicoDeIdentificacion.isValid(it) }
assertEquals(listOf("2643 13860 0101"), accepted)

val problems = inputs.mapNotNull { GuatemalaCodigoUnicoDeIdentificacion.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { GuatemalaCodigoUnicoDeIdentificacion.parse("\u00a7643 13860 0101") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(GuatemalaCodigoUnicoDeIdentificacion.parseOrNull("\u00a7643 13860 0101"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2643 13860 0101` | `null` |
| `2643138602301` | `ErrorKind.STRUCTURE` |
| `2643138600118` | `ErrorKind.STRUCTURE` |
| `2643138600117` | `null` |
| `264313860010` | `ErrorKind.LENGTH` |
| `§643 13860 0101` | `ErrorKind.CHARACTERS` |

## Format

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

## Validation rules

Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the department and the municipality are checked, not the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§643 13860 0101` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `264313860010` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `2643138602301` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `GuatemalaCodigoUnicoDeIdentificacion.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `GuatemalaCodigoUnicoDeIdentificacion.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `GuatemalaCodigoUnicoDeIdentificacion.compact(value: String): String` | The normalized form that is validated and stored. |
| `GuatemalaCodigoUnicoDeIdentificacion` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `GuatemalaCodigoUnicoDeIdentificacion` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `guatemala-codigo-unico-de-identificacion` for every input.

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

- [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)
- [Specification](spec/index.md)
- Lily Design System `guatemala-codigo-unico-de-identificacion-input` and `guatemala-codigo-unico-de-identificacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
