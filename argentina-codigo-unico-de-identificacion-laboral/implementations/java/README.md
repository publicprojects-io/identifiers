# argentina-codigo-unico-de-identificacion-laboral-with-java

Validate the **Unique Labour Identification Code (CUIL)** of **Argentina** — Código Único de Identificación Laboral (CUIL) (Argentina) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust): same rules, same results.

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

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>argentina-codigo-unico-de-identificacion-laboral-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:argentina-codigo-unico-de-identificacion-laboral-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.argentina_codigo_unico_de_identificacion_laboral` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral;

// A well-formed value passes.
ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("20-12345678-6"); // Optional.empty
ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid("20-12345678-6"); // true

// A malformed value fails with the rule it broke.
ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("\u00a70-12345678-6"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "20-12345678-6";
if (ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException;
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

Optional<ErrorKind> error = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("\u00a70-12345678-6");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

ArgentinaCodigoUnicoDeIdentificacionLaboral id = ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6");
assertEquals("20123456786", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("20123456786", ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6"));
```

### 5. Check many values at once

```java
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("20-12345678-6", "\u00a70-12345678-6", "");
List<String> accepted = inputs.stream().filter(ArgentinaCodigoUnicoDeIdentificacionLaboral::isValid).toList();
assertEquals(List.of("20-12345678-6"), accepted);

long problems = inputs.stream().map(ArgentinaCodigoUnicoDeIdentificacionLaboral::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ArgentinaCodigoUnicoDeIdentificacionLaboral;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.ErrorKind;
import io.publicprojects.argentina_codigo_unico_de_identificacion_laboral.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("\u00a70-12345678-6"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse("\u00a70-12345678-6").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `20-12345678-6` | `Optional.empty()` |
| `2012345678` | `Optional.of(ErrorKind.LENGTH)` |
| `00123456786` | `Optional.of(ErrorKind.STRUCTURE)` |
| `30123456786` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§0-12345678-6` | `Optional.of(ErrorKind.CHARACTERS)` |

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
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(String) : String` | The normalized form that is validated and stored. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- [Specification](spec/index.md)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
