# espana-codigo-de-identificacion-fiscal-with-kotlin

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:espana-codigo-de-identificacion-fiscal-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>espana-codigo-de-identificacion-fiscal-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.espana_codigo_de_identificacion_fiscal`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal

// A well-formed value passes.
EspanaCodigoDeIdentificacionFiscal.validate("12345678Z") // null
EspanaCodigoDeIdentificacionFiscal.isValid("12345678Z") // true

// A malformed value fails with the rule it broke.
EspanaCodigoDeIdentificacionFiscal.validate("\u00a72345678Z") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException
import kotlin.test.*

val typed = "12345678Z"
if (EspanaCodigoDeIdentificacionFiscal.validate(typed) == null) {
    // Accept the value.
}
assertTrue(EspanaCodigoDeIdentificacionFiscal.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = EspanaCodigoDeIdentificacionFiscal.validate("\u00a72345678Z")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException
import kotlin.test.*

val id = EspanaCodigoDeIdentificacionFiscal.parse("12345678Z")
assertEquals("12345678Z", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException
import kotlin.test.*

assertEquals("12345678Z", EspanaCodigoDeIdentificacionFiscal.compact("12345678Z"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException
import kotlin.test.*

val inputs = listOf("12345678Z", "\u00a72345678Z", "")
val accepted = inputs.filter { EspanaCodigoDeIdentificacionFiscal.isValid(it) }
assertEquals(listOf("12345678Z"), accepted)

val problems = inputs.mapNotNull { EspanaCodigoDeIdentificacionFiscal.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { EspanaCodigoDeIdentificacionFiscal.parse("\u00a72345678Z") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(EspanaCodigoDeIdentificacionFiscal.parseOrNull("\u00a72345678Z"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678Z` | `null` |
| `00000000T` | `null` |
| `00000022E` | `null` |
| `12345678A` | `ErrorKind.CHECKSUM` |
| `12345678U` | `ErrorKind.CHECKSUM` |
| `1234567Z` | `ErrorKind.LENGTH` |
| `12345678z` | `ErrorKind.CHARACTERS` |
| `X2345678Z` | `ErrorKind.STRUCTURE` |
| `99111222J` | `null` |
| `99111222M` | `ErrorKind.CHECKSUM` |
| `§2345678Z` | `ErrorKind.CHARACTERS` |

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Validation rules

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678z` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1234567Z` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `X2345678Z` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `12345678A` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EspanaCodigoDeIdentificacionFiscal.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `EspanaCodigoDeIdentificacionFiscal.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `EspanaCodigoDeIdentificacionFiscal.compact(value: String): String` | The normalized form that is validated and stored. |
| `EspanaCodigoDeIdentificacionFiscal` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `EspanaCodigoDeIdentificacionFiscal` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `espana-codigo-de-identificacion-fiscal` for every input.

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

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- [Specification](spec/index.md)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
