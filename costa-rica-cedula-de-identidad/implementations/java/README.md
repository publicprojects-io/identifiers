# costa-rica-cedula-de-identidad-with-java

Validate the **Identity Card Number** of **Costa Rica** — Cédula de Identidad (Cédula de Persona Física) (Costa Rica) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`costa-rica-cedula-de-identidad`](https://github.com/publicprojects-io/costa-rica-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

**Where to find it:** Printed on the cédula issued by the Tribunal Supremo de Elecciones, and used for tax, banking and health services.

| | |
|---|---|
| Country | Costa Rica, ISO 3166 code `CR` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad (Cédula de Persona Física) |
| Check digit | none published; format rules only |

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
  <artifactId>costa-rica-cedula-de-identidad-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:costa-rica-cedula-de-identidad-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.costa_rica_cedula_de_identidad` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.costa_rica_cedula_de_identidad.CostaRicaCedulaDeIdentidad;

// A well-formed value passes.
CostaRicaCedulaDeIdentidad.validate("1-0613-0584"); // Optional.empty
CostaRicaCedulaDeIdentidad.isValid("1-0613-0584"); // true

// A malformed value fails with the rule it broke.
CostaRicaCedulaDeIdentidad.validate("\u00a7-0613-0584"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.costa_rica_cedula_de_identidad.CostaRicaCedulaDeIdentidad;
import io.publicprojects.costa_rica_cedula_de_identidad.ErrorKind;
import io.publicprojects.costa_rica_cedula_de_identidad.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "1-0613-0584";
if (CostaRicaCedulaDeIdentidad.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(CostaRicaCedulaDeIdentidad.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.costa_rica_cedula_de_identidad.CostaRicaCedulaDeIdentidad;
import io.publicprojects.costa_rica_cedula_de_identidad.ErrorKind;
import io.publicprojects.costa_rica_cedula_de_identidad.IdentifierException;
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

Optional<ErrorKind> error = CostaRicaCedulaDeIdentidad.validate("\u00a7-0613-0584");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.costa_rica_cedula_de_identidad.CostaRicaCedulaDeIdentidad;
import io.publicprojects.costa_rica_cedula_de_identidad.ErrorKind;
import io.publicprojects.costa_rica_cedula_de_identidad.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

CostaRicaCedulaDeIdentidad id = CostaRicaCedulaDeIdentidad.parse("1-0613-0584");
assertEquals("106130584", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.costa_rica_cedula_de_identidad.CostaRicaCedulaDeIdentidad;
import io.publicprojects.costa_rica_cedula_de_identidad.ErrorKind;
import io.publicprojects.costa_rica_cedula_de_identidad.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("106130584", CostaRicaCedulaDeIdentidad.compact("1-0613-0584"));
```

### 5. Check many values at once

```java
import io.publicprojects.costa_rica_cedula_de_identidad.CostaRicaCedulaDeIdentidad;
import io.publicprojects.costa_rica_cedula_de_identidad.ErrorKind;
import io.publicprojects.costa_rica_cedula_de_identidad.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("1-0613-0584", "\u00a7-0613-0584", "");
List<String> accepted = inputs.stream().filter(CostaRicaCedulaDeIdentidad::isValid).toList();
assertEquals(List.of("1-0613-0584"), accepted);

long problems = inputs.stream().map(CostaRicaCedulaDeIdentidad::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.costa_rica_cedula_de_identidad.CostaRicaCedulaDeIdentidad;
import io.publicprojects.costa_rica_cedula_de_identidad.ErrorKind;
import io.publicprojects.costa_rica_cedula_de_identidad.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> CostaRicaCedulaDeIdentidad.parse("\u00a7-0613-0584"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(CostaRicaCedulaDeIdentidad.tryParse("\u00a7-0613-0584").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1-0613-0584` | `Optional.empty()` |
| `1-613-584` | `Optional.empty()` |
| `0106130584` | `Optional.empty()` |
| `0006130584` | `Optional.of(ErrorKind.STRUCTURE)` |
| `10613058` | `Optional.of(ErrorKind.LENGTH)` |
| `§-0613-0584` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

## Validation rules

A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-0613-0584` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `10613058` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0006130584` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CostaRicaCedulaDeIdentidad.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `CostaRicaCedulaDeIdentidad.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `CostaRicaCedulaDeIdentidad.compact(String) : String` | The normalized form that is validated and stored. |
| `CostaRicaCedulaDeIdentidad` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `costa-rica-cedula-de-identidad` for every input.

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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))
- [Specification](spec/index.md)
- Lily Design System `costa-rica-cedula-de-identidad-input` and `costa-rica-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
