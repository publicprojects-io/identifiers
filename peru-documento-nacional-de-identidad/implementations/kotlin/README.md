# peru-documento-nacional-de-identidad-with-kotlin

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:peru-documento-nacional-de-identidad-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>peru-documento-nacional-de-identidad-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.peru_documento_nacional_de_identidad`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.peru_documento_nacional_de_identidad.PeruDocumentoNacionalDeIdentidad

// A well-formed value passes.
PeruDocumentoNacionalDeIdentidad.validate("10117410-2") // null
PeruDocumentoNacionalDeIdentidad.isValid("10117410-2") // true

// A malformed value fails with the rule it broke.
PeruDocumentoNacionalDeIdentidad.validate("\u00a70117410-2") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.peru_documento_nacional_de_identidad.PeruDocumentoNacionalDeIdentidad
import io.publicprojects.peru_documento_nacional_de_identidad.ErrorKind
import io.publicprojects.peru_documento_nacional_de_identidad.IdentifierException
import kotlin.test.*

val typed = "10117410-2"
if (PeruDocumentoNacionalDeIdentidad.validate(typed) == null) {
    // Accept the value.
}
assertTrue(PeruDocumentoNacionalDeIdentidad.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.peru_documento_nacional_de_identidad.PeruDocumentoNacionalDeIdentidad
import io.publicprojects.peru_documento_nacional_de_identidad.ErrorKind
import io.publicprojects.peru_documento_nacional_de_identidad.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = PeruDocumentoNacionalDeIdentidad.validate("\u00a70117410-2")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.peru_documento_nacional_de_identidad.PeruDocumentoNacionalDeIdentidad
import io.publicprojects.peru_documento_nacional_de_identidad.ErrorKind
import io.publicprojects.peru_documento_nacional_de_identidad.IdentifierException
import kotlin.test.*

val id = PeruDocumentoNacionalDeIdentidad.parse("10117410-2")
assertEquals("101174102", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.peru_documento_nacional_de_identidad.PeruDocumentoNacionalDeIdentidad
import io.publicprojects.peru_documento_nacional_de_identidad.ErrorKind
import io.publicprojects.peru_documento_nacional_de_identidad.IdentifierException
import kotlin.test.*

assertEquals("101174102", PeruDocumentoNacionalDeIdentidad.compact("10117410-2"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.peru_documento_nacional_de_identidad.PeruDocumentoNacionalDeIdentidad
import io.publicprojects.peru_documento_nacional_de_identidad.ErrorKind
import io.publicprojects.peru_documento_nacional_de_identidad.IdentifierException
import kotlin.test.*

val inputs = listOf("10117410-2", "\u00a70117410-2", "")
val accepted = inputs.filter { PeruDocumentoNacionalDeIdentidad.isValid(it) }
assertEquals(listOf("10117410-2"), accepted)

val problems = inputs.mapNotNull { PeruDocumentoNacionalDeIdentidad.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.peru_documento_nacional_de_identidad.PeruDocumentoNacionalDeIdentidad
import io.publicprojects.peru_documento_nacional_de_identidad.ErrorKind
import io.publicprojects.peru_documento_nacional_de_identidad.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { PeruDocumentoNacionalDeIdentidad.parse("\u00a70117410-2") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(PeruDocumentoNacionalDeIdentidad.parseOrNull("\u00a70117410-2"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10117410-2` | `null` |
| `10117410` | `null` |
| `10117410-G` | `null` |
| `10117410-3` | `ErrorKind.CHECKSUM` |
| `1011741020` | `ErrorKind.LENGTH` |
| `§0117410-2` | `ErrorKind.CHARACTERS` |

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Validation rules

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0117410-2` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1011741020` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `10117410-3` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PeruDocumentoNacionalDeIdentidad.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `PeruDocumentoNacionalDeIdentidad.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `PeruDocumentoNacionalDeIdentidad.compact(value: String): String` | The normalized form that is validated and stored. |
| `PeruDocumentoNacionalDeIdentidad` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `PeruDocumentoNacionalDeIdentidad` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `peru-documento-nacional-de-identidad` for every input.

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

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- [Specification](spec/index.md)
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
