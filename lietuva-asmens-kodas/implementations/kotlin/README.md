# lietuva-asmens-kodas-with-kotlin

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:lietuva-asmens-kodas-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>lietuva-asmens-kodas-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.lietuva_asmens_kodas`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas

// A well-formed value passes.
LietuvaAsmensKodas.validate("33309240064") // null
LietuvaAsmensKodas.isValid("33309240064") // true

// A malformed value fails with the rule it broke.
LietuvaAsmensKodas.validate("\u00a73309240064") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas
import io.publicprojects.lietuva_asmens_kodas.ErrorKind
import io.publicprojects.lietuva_asmens_kodas.IdentifierException
import kotlin.test.*

val typed = "33309240064"
if (LietuvaAsmensKodas.validate(typed) == null) {
    // Accept the value.
}
assertTrue(LietuvaAsmensKodas.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas
import io.publicprojects.lietuva_asmens_kodas.ErrorKind
import io.publicprojects.lietuva_asmens_kodas.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = LietuvaAsmensKodas.validate("\u00a73309240064")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas
import io.publicprojects.lietuva_asmens_kodas.ErrorKind
import io.publicprojects.lietuva_asmens_kodas.IdentifierException
import kotlin.test.*

val id = LietuvaAsmensKodas.parse("33309240064")
assertEquals("33309240064", id.value)
assertEquals("stored 11 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas
import io.publicprojects.lietuva_asmens_kodas.ErrorKind
import io.publicprojects.lietuva_asmens_kodas.IdentifierException
import kotlin.test.*

assertEquals("33309240064", LietuvaAsmensKodas.compact("33309240064"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas
import io.publicprojects.lietuva_asmens_kodas.ErrorKind
import io.publicprojects.lietuva_asmens_kodas.IdentifierException
import kotlin.test.*

val inputs = listOf("33309240064", "\u00a73309240064", "")
val accepted = inputs.filter { LietuvaAsmensKodas.isValid(it) }
assertEquals(listOf("33309240064"), accepted)

val problems = inputs.mapNotNull { LietuvaAsmensKodas.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas
import io.publicprojects.lietuva_asmens_kodas.ErrorKind
import io.publicprojects.lietuva_asmens_kodas.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { LietuvaAsmensKodas.parse("\u00a73309240064") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(LietuvaAsmensKodas.parseOrNull("\u00a73309240064"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `33309240064` | `null` |
| `39001010841` | `null` |
| `39001010590` | `null` |
| `3900101000` | `ErrorKind.LENGTH` |
| `3900101000x` | `ErrorKind.CHARACTERS` |
| `03309240064` | `ErrorKind.STRUCTURE` |
| `33319240064` | `ErrorKind.DATE` |
| `13309240064` | `ErrorKind.CHECKSUM` |
| `§3309240064` | `ErrorKind.CHARACTERS` |

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Validation rules

Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3900101000x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `3900101000` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `03309240064` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `33319240064` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `13309240064` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LietuvaAsmensKodas.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `LietuvaAsmensKodas.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `LietuvaAsmensKodas.compact(value: String): String` | The normalized form that is validated and stored. |
| `LietuvaAsmensKodas` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `LietuvaAsmensKodas` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `lietuva-asmens-kodas` for every input.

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

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- [Specification](spec/index.md)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
