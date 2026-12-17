# yisrael-teudat-zehut-with-kotlin

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`yisrael-teudat-zehut`](https://github.com/publicprojects-io/yisrael-teudat-zehut/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:yisrael-teudat-zehut-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>yisrael-teudat-zehut-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.yisrael_teudat_zehut`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut

// A well-formed value passes.
YisraelTeudatZehut.validate("000000018") // null
YisraelTeudatZehut.isValid("000000018") // true

// A malformed value fails with the rule it broke.
YisraelTeudatZehut.validate("\u00a700000018") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut
import io.publicprojects.yisrael_teudat_zehut.ErrorKind
import io.publicprojects.yisrael_teudat_zehut.IdentifierException
import kotlin.test.*

val typed = "000000018"
if (YisraelTeudatZehut.validate(typed) == null) {
    // Accept the value.
}
assertTrue(YisraelTeudatZehut.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut
import io.publicprojects.yisrael_teudat_zehut.ErrorKind
import io.publicprojects.yisrael_teudat_zehut.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = YisraelTeudatZehut.validate("\u00a700000018")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut
import io.publicprojects.yisrael_teudat_zehut.ErrorKind
import io.publicprojects.yisrael_teudat_zehut.IdentifierException
import kotlin.test.*

val id = YisraelTeudatZehut.parse("000000018")
assertEquals("000000018", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut
import io.publicprojects.yisrael_teudat_zehut.ErrorKind
import io.publicprojects.yisrael_teudat_zehut.IdentifierException
import kotlin.test.*

assertEquals("000000018", YisraelTeudatZehut.compact("000000018"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut
import io.publicprojects.yisrael_teudat_zehut.ErrorKind
import io.publicprojects.yisrael_teudat_zehut.IdentifierException
import kotlin.test.*

val inputs = listOf("000000018", "\u00a700000018", "")
val accepted = inputs.filter { YisraelTeudatZehut.isValid(it) }
assertEquals(listOf("000000018"), accepted)

val problems = inputs.mapNotNull { YisraelTeudatZehut.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut
import io.publicprojects.yisrael_teudat_zehut.ErrorKind
import io.publicprojects.yisrael_teudat_zehut.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { YisraelTeudatZehut.parse("\u00a700000018") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(YisraelTeudatZehut.parseOrNull("\u00a700000018"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `000000018` | `null` |
| `123456782` | `null` |
| `123456783` | `ErrorKind.CHECKSUM` |
| `18` | `ErrorKind.LENGTH` |
| `12345678x` | `ErrorKind.CHARACTERS` |
| `000000019` | `ErrorKind.CHECKSUM` |
| `§00000018` | `ErrorKind.CHARACTERS` |

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Validation rules

Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `18` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `YisraelTeudatZehut.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `YisraelTeudatZehut.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `YisraelTeudatZehut.compact(value: String): String` | The normalized form that is validated and stored. |
| `YisraelTeudatZehut` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Strict.** Compiled with all warnings as errors; `YisraelTeudatZehut` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `yisrael-teudat-zehut` for every input.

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

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- [Specification](spec/index.md)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
