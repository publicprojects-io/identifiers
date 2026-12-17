# latvija-personas-kods-with-java

Validate the **Personal Code** of **Latvia** — Personas kods (Latvija) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

**Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

| | |
|---|---|
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>latvija-personas-kods-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:latvija-personas-kods-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.latvija_personas_kods` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods;

// A well-formed value passes.
LatvijaPersonasKods.validate("161175-19997"); // Optional.empty
LatvijaPersonasKods.isValid("161175-19997"); // true

// A malformed value fails with the rule it broke.
LatvijaPersonasKods.validate("\u00a761175-19997"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods;
import io.publicprojects.latvija_personas_kods.ErrorKind;
import io.publicprojects.latvija_personas_kods.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "161175-19997";
if (LatvijaPersonasKods.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(LatvijaPersonasKods.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods;
import io.publicprojects.latvija_personas_kods.ErrorKind;
import io.publicprojects.latvija_personas_kods.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
        case CHARACTERS -> "This number contains characters that are not allowed.";
        case LENGTH -> "This number has the wrong number of characters.";
        case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
        case DATE -> "The date of birth in this number is not a real date.";
        case STRUCTURE -> "This number does not follow the issuing rules.";
};

Optional<ErrorKind> error = LatvijaPersonasKods.validate("\u00a761175-19997");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods;
import io.publicprojects.latvija_personas_kods.ErrorKind;
import io.publicprojects.latvija_personas_kods.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

LatvijaPersonasKods id = LatvijaPersonasKods.parse("161175-19997");
assertEquals("16117519997", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods;
import io.publicprojects.latvija_personas_kods.ErrorKind;
import io.publicprojects.latvija_personas_kods.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("16117519997", LatvijaPersonasKods.compact("161175-19997"));
```

### 5. Check many values at once

```java
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods;
import io.publicprojects.latvija_personas_kods.ErrorKind;
import io.publicprojects.latvija_personas_kods.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("161175-19997", "\u00a761175-19997", "");
List<String> accepted = inputs.stream().filter(LatvijaPersonasKods::isValid).toList();
assertEquals(List.of("161175-19997"), accepted);

long problems = inputs.stream().map(LatvijaPersonasKods::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods;
import io.publicprojects.latvija_personas_kods.ErrorKind;
import io.publicprojects.latvija_personas_kods.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> LatvijaPersonasKods.parse("\u00a761175-19997"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(LatvijaPersonasKods.tryParse("\u00a761175-19997").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `161175-19997` | `Optional.empty()` |
| `32123456789` | `Optional.empty()` |
| `161175-19998` | `Optional.of(ErrorKind.CHECKSUM)` |
| `311175-19997` | `Optional.of(ErrorKind.DATE)` |
| `161175-39997` | `Optional.of(ErrorKind.STRUCTURE)` |
| `161175-1999` | `Optional.of(ErrorKind.LENGTH)` |
| `161175-1999x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `32009999999` | `Optional.empty()` |
| `290200-20017` | `Optional.empty()` |
| `290200-00017` | `Optional.of(ErrorKind.DATE)` |
| `§61175-19997` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Validation rules

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `161175-1999x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `161175-1999` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `161175-39997` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `311175-19997` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `161175-19998` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LatvijaPersonasKods.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `LatvijaPersonasKods.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `LatvijaPersonasKods.compact(String) : String` | The normalized form that is validated and stored. |
| `LatvijaPersonasKods` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`. |

A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Javadoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.
- **Same as Rust.** Results match the Rust crate `latvija-personas-kods` for every input.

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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- [Specification](spec/index.md)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
