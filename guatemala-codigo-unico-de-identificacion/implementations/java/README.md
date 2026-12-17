# guatemala-codigo-unico-de-identificacion-with-java

Validate the **Unique Identification Code (CUI)** of **Guatemala** — Código Único de Identificación (CUI) (Guatemala) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`guatemala-codigo-unico-de-identificacion`](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/tree/main/implementations/rust): same rules, same results.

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

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>guatemala-codigo-unico-de-identificacion-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:guatemala-codigo-unico-de-identificacion-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.guatemala_codigo_unico_de_identificacion` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion;

// A well-formed value passes.
GuatemalaCodigoUnicoDeIdentificacion.validate("2643 13860 0101"); // Optional.empty
GuatemalaCodigoUnicoDeIdentificacion.isValid("2643 13860 0101"); // true

// A malformed value fails with the rule it broke.
GuatemalaCodigoUnicoDeIdentificacion.validate("\u00a7643 13860 0101"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "2643 13860 0101";
if (GuatemalaCodigoUnicoDeIdentificacion.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(GuatemalaCodigoUnicoDeIdentificacion.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException;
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

Optional<ErrorKind> error = GuatemalaCodigoUnicoDeIdentificacion.validate("\u00a7643 13860 0101");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

GuatemalaCodigoUnicoDeIdentificacion id = GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101");
assertEquals("2643138600101", id.value());
assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("2643138600101", GuatemalaCodigoUnicoDeIdentificacion.compact("2643 13860 0101"));
```

### 5. Check many values at once

```java
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("2643 13860 0101", "\u00a7643 13860 0101", "");
List<String> accepted = inputs.stream().filter(GuatemalaCodigoUnicoDeIdentificacion::isValid).toList();
assertEquals(List.of("2643 13860 0101"), accepted);

long problems = inputs.stream().map(GuatemalaCodigoUnicoDeIdentificacion::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.guatemala_codigo_unico_de_identificacion.GuatemalaCodigoUnicoDeIdentificacion;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.ErrorKind;
import io.publicprojects.guatemala_codigo_unico_de_identificacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> GuatemalaCodigoUnicoDeIdentificacion.parse("\u00a7643 13860 0101"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(GuatemalaCodigoUnicoDeIdentificacion.tryParse("\u00a7643 13860 0101").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2643 13860 0101` | `Optional.empty()` |
| `2643138602301` | `Optional.of(ErrorKind.STRUCTURE)` |
| `2643138600118` | `Optional.of(ErrorKind.STRUCTURE)` |
| `2643138600117` | `Optional.empty()` |
| `264313860010` | `Optional.of(ErrorKind.LENGTH)` |
| `§643 13860 0101` | `Optional.of(ErrorKind.CHARACTERS)` |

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
| `GuatemalaCodigoUnicoDeIdentificacion.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `GuatemalaCodigoUnicoDeIdentificacion.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `GuatemalaCodigoUnicoDeIdentificacion.compact(String) : String` | The normalized form that is validated and stored. |
| `GuatemalaCodigoUnicoDeIdentificacion` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)
- [Specification](spec/index.md)
- Lily Design System `guatemala-codigo-unico-de-identificacion-input` and `guatemala-codigo-unico-de-identificacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
