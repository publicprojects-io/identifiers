# argentina-codigo-unico-de-identificacion-laboral-with-kotlin

Validate the **Unique Labour Identification Code (CUIL)** of **Argentina** — Código Único de Identificación Laboral (CUIL) (Argentina) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust): same rules, same results.

## Introduction

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

**Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

| | |
|---|---|
| Country | Argentina, ISO 3166 code `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:argentina-codigo-unico-de-identificacion-laboral-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>argentina-codigo-unico-de-identificacion-laboral-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.argentina_codigo_unico_de_identificacion_laboral`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral

// A well-formed value passes.
ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("20-12345678-6") // null
ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid("20-12345678-6") // true

// A malformed value fails with the rule it broke.
ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("\u00a70-12345678-6") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException
import kotlin.test.*

val typed = "20-12345678-6"
if (ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(typed) == null) {
    // Accept the value.
}
assertTrue(ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("\u00a70-12345678-6")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException
import kotlin.test.*

val id = ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6")
assertEquals("20123456786", id.value)
assertEquals("stored 11 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException
import kotlin.test.*

assertEquals("20123456786", ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException
import kotlin.test.*

val inputs = listOf("20-12345678-6", "\u00a70-12345678-6", "")
val accepted = inputs.filter { ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(it) }
assertEquals(listOf("20-12345678-6"), accepted)

val problems = inputs.mapNotNull { ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("\u00a70-12345678-6") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(ArgentinaCodigoUnicoDeIdentificacionLaboral.parseOrNull("\u00a70-12345678-6"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `20-12345678-6` | `null` |
| `2012345678` | `ErrorKind.LENGTH` |
| `00123456786` | `ErrorKind.STRUCTURE` |
| `30123456786` | `ErrorKind.CHECKSUM` |
| `§0-12345678-6` | `ErrorKind.CHARACTERS` |

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Validation rules

Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0-12345678-6` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `2012345678` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00123456786` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `30123456786` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(value: String): String` | The normalized form that is validated and stored. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `ArgentinaCodigoUnicoDeIdentificacionLaboral` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `argentina-codigo-unico-de-identificacion-laboral` for every input.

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

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- [Specification](spec/index.md)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
