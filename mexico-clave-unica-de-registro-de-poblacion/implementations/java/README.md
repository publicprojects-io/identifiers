# mexico-clave-unica-de-registro-de-poblacion-with-java

Validate the **Unique Population Registry Code (CURP)** of **Mexico** — Clave Única de Registro de Población (CURP) (México) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`mexico-clave-unica-de-registro-de-poblacion`](https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

**Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

| | |
|---|---|
| Country | Mexico (México), ISO 3166 code `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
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
  <artifactId>mexico-clave-unica-de-registro-de-poblacion-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:mexico-clave-unica-de-registro-de-poblacion-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.mexico_clave_unica_de_registro_de_poblacion` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion;

// A well-formed value passes.
MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00"); // Optional.empty
MexicoClaveUnicaDeRegistroDePoblacion.isValid("GODE561231HDFRRN00"); // true

// A malformed value fails with the rule it broke.
MexicoClaveUnicaDeRegistroDePoblacion.validate("\u00a7ODE561231HDFRRN00"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.ErrorKind;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "GODE561231HDFRRN00";
if (MexicoClaveUnicaDeRegistroDePoblacion.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(MexicoClaveUnicaDeRegistroDePoblacion.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.ErrorKind;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.IdentifierException;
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

Optional<ErrorKind> error = MexicoClaveUnicaDeRegistroDePoblacion.validate("\u00a7ODE561231HDFRRN00");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.ErrorKind;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

MexicoClaveUnicaDeRegistroDePoblacion id = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00");
assertEquals("GODE561231HDFRRN00", id.value());
assertEquals("stored 18 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.ErrorKind;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("GODE561231HDFRRN00", MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00"));
```

### 5. Check many values at once

```java
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.ErrorKind;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("GODE561231HDFRRN00", "\u00a7ODE561231HDFRRN00", "");
List<String> accepted = inputs.stream().filter(MexicoClaveUnicaDeRegistroDePoblacion::isValid).toList();
assertEquals(List.of("GODE561231HDFRRN00"), accepted);

long problems = inputs.stream().map(MexicoClaveUnicaDeRegistroDePoblacion::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.ErrorKind;
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> MexicoClaveUnicaDeRegistroDePoblacion.parse("\u00a7ODE561231HDFRRN00"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(MexicoClaveUnicaDeRegistroDePoblacion.tryParse("\u00a7ODE561231HDFRRN00").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `GODE561231HDFRRN00` | `Optional.empty()` |
| `HEGG560427MVZRRL04` | `Optional.empty()` |
| `GODE561231HDFRRN0` | `Optional.of(ErrorKind.LENGTH)` |
| `0ODE561231HDFRRN00` | `Optional.of(ErrorKind.STRUCTURE)` |
| `GODE560231HDFRRN00` | `Optional.of(ErrorKind.DATE)` |
| `AODE561231HDFRRN00` | `Optional.of(ErrorKind.CHECKSUM)` |
| `GODE560229XDFRRN04` | `Optional.empty()` |
| `GODE561231ÑDFRRN00` | `Optional.of(ErrorKind.STRUCTURE)` |
| `GODE561231ZDFRRN00` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§ODE561231HDFRRN00` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Validation rules

Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ODE561231HDFRRN00` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `GODE561231HDFRRN0` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0ODE561231HDFRRN00` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `GODE560231HDFRRN00` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `AODE561231HDFRRN00` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `MexicoClaveUnicaDeRegistroDePoblacion.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `MexicoClaveUnicaDeRegistroDePoblacion.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `MexicoClaveUnicaDeRegistroDePoblacion.compact(String) : String` | The normalized form that is validated and stored. |
| `MexicoClaveUnicaDeRegistroDePoblacion` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `mexico-clave-unica-de-registro-de-poblacion` for every input.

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

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- [Specification](spec/index.md)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
