# colombia-cedula-de-ciudadania-with-kotlin

Validate the **Citizenship Card Number** of **Colombia** — Cédula de Ciudadanía (Colombia) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`colombia-cedula-de-ciudadania`](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania/tree/main/implementations/rust): same rules, same results.

## Introduction

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

**Where to find it:** Printed on the Cédula de Ciudadanía issued by the Registraduría Nacional del Estado Civil, and asked for by EPS health-insurance providers, banks and government services.

| | |
|---|---|
| Country | Colombia, ISO 3166 code `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:colombia-cedula-de-ciudadania-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>colombia-cedula-de-ciudadania-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.colombia_cedula_de_ciudadania`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.colombia_cedula_de_ciudadania.ColombiaCedulaDeCiudadania

// A well-formed value passes.
ColombiaCedulaDeCiudadania.validate("1.020.304.050") // null
ColombiaCedulaDeCiudadania.isValid("1.020.304.050") // true

// A malformed value fails with the rule it broke.
ColombiaCedulaDeCiudadania.validate("\u00a7.020.304.050") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.colombia_cedula_de_ciudadania.ColombiaCedulaDeCiudadania
import io.publicprojects.colombia_cedula_de_ciudadania.ErrorKind
import io.publicprojects.colombia_cedula_de_ciudadania.IdentifierException
import kotlin.test.*

val typed = "1.020.304.050"
if (ColombiaCedulaDeCiudadania.validate(typed) == null) {
    // Accept the value.
}
assertTrue(ColombiaCedulaDeCiudadania.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.colombia_cedula_de_ciudadania.ColombiaCedulaDeCiudadania
import io.publicprojects.colombia_cedula_de_ciudadania.ErrorKind
import io.publicprojects.colombia_cedula_de_ciudadania.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = ColombiaCedulaDeCiudadania.validate("\u00a7.020.304.050")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.colombia_cedula_de_ciudadania.ColombiaCedulaDeCiudadania
import io.publicprojects.colombia_cedula_de_ciudadania.ErrorKind
import io.publicprojects.colombia_cedula_de_ciudadania.IdentifierException
import kotlin.test.*

val id = ColombiaCedulaDeCiudadania.parse("1.020.304.050")
assertEquals("1020304050", id.value)
assertEquals("stored 10 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.colombia_cedula_de_ciudadania.ColombiaCedulaDeCiudadania
import io.publicprojects.colombia_cedula_de_ciudadania.ErrorKind
import io.publicprojects.colombia_cedula_de_ciudadania.IdentifierException
import kotlin.test.*

assertEquals("1020304050", ColombiaCedulaDeCiudadania.compact("1.020.304.050"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.colombia_cedula_de_ciudadania.ColombiaCedulaDeCiudadania
import io.publicprojects.colombia_cedula_de_ciudadania.ErrorKind
import io.publicprojects.colombia_cedula_de_ciudadania.IdentifierException
import kotlin.test.*

val inputs = listOf("1.020.304.050", "\u00a7.020.304.050", "")
val accepted = inputs.filter { ColombiaCedulaDeCiudadania.isValid(it) }
assertEquals(listOf("1.020.304.050"), accepted)

val problems = inputs.mapNotNull { ColombiaCedulaDeCiudadania.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.colombia_cedula_de_ciudadania.ColombiaCedulaDeCiudadania
import io.publicprojects.colombia_cedula_de_ciudadania.ErrorKind
import io.publicprojects.colombia_cedula_de_ciudadania.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { ColombiaCedulaDeCiudadania.parse("\u00a7.020.304.050") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(ColombiaCedulaDeCiudadania.parseOrNull("\u00a7.020.304.050"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1.020.304.050` | `null` |
| `10203040500` | `ErrorKind.LENGTH` |
| `§.020.304.050` | `ErrorKind.CHARACTERS` |

## Format

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

## Validation rules

Six to ten digits, usually written with dots as thousands separators. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§.020.304.050` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `10203040500` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ColombiaCedulaDeCiudadania.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `ColombiaCedulaDeCiudadania.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `ColombiaCedulaDeCiudadania.compact(value: String): String` | The normalized form that is validated and stored. |
| `ColombiaCedulaDeCiudadania` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `ColombiaCedulaDeCiudadania` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `colombia-cedula-de-ciudadania` for every input.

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

- [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `colombia-cedula-de-ciudadania-input` and `colombia-cedula-de-ciudadania-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
