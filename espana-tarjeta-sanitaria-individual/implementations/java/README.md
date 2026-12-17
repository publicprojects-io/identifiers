# espana-tarjeta-sanitaria-individual-with-java

Validate the **Individual Health Card (TSI)** of **Spain** — Tarjeta Sanitaria Individual (TSI) (España) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`espana-tarjeta-sanitaria-individual`](https://github.com/publicprojects-io/espana-tarjeta-sanitaria-individual/tree/main/implementations/rust): same rules, same results.

## Introduction

Individual health card issued by the autonomous regional health administrations and INGESA, linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de Salud) and valid throughout Spain's National Health System.

**Where to find it:** Plastic Tarjeta Sanitaria Individual card issued by the regional health service, prescriptions, hospital identity bands, and the Mi Carpeta Ciudadana portal.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Individual Health Card (TSI) |
| Native name | Tarjeta Sanitaria Individual (TSI) |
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
  <artifactId>espana-tarjeta-sanitaria-individual-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:espana-tarjeta-sanitaria-individual-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.espana_tarjeta_sanitaria_individual` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.espana_tarjeta_sanitaria_individual.EspanaTarjetaSanitariaIndividual;

// A well-formed value passes.
EspanaTarjetaSanitariaIndividual.validate("BBBB12345678"); // Optional.empty
EspanaTarjetaSanitariaIndividual.isValid("BBBB12345678"); // true

// A malformed value fails with the rule it broke.
EspanaTarjetaSanitariaIndividual.validate("\u00a7BBB12345678"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.espana_tarjeta_sanitaria_individual.EspanaTarjetaSanitariaIndividual;
import io.publicprojects.espana_tarjeta_sanitaria_individual.ErrorKind;
import io.publicprojects.espana_tarjeta_sanitaria_individual.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "BBBB12345678";
if (EspanaTarjetaSanitariaIndividual.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(EspanaTarjetaSanitariaIndividual.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.espana_tarjeta_sanitaria_individual.EspanaTarjetaSanitariaIndividual;
import io.publicprojects.espana_tarjeta_sanitaria_individual.ErrorKind;
import io.publicprojects.espana_tarjeta_sanitaria_individual.IdentifierException;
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

Optional<ErrorKind> error = EspanaTarjetaSanitariaIndividual.validate("\u00a7BBB12345678");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.espana_tarjeta_sanitaria_individual.EspanaTarjetaSanitariaIndividual;
import io.publicprojects.espana_tarjeta_sanitaria_individual.ErrorKind;
import io.publicprojects.espana_tarjeta_sanitaria_individual.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

EspanaTarjetaSanitariaIndividual id = EspanaTarjetaSanitariaIndividual.parse("BBBB12345678");
assertEquals("BBBB12345678", id.value());
assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.espana_tarjeta_sanitaria_individual.EspanaTarjetaSanitariaIndividual;
import io.publicprojects.espana_tarjeta_sanitaria_individual.ErrorKind;
import io.publicprojects.espana_tarjeta_sanitaria_individual.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("BBBB12345678", EspanaTarjetaSanitariaIndividual.compact("BBBB12345678"));
```

### 5. Check many values at once

```java
import io.publicprojects.espana_tarjeta_sanitaria_individual.EspanaTarjetaSanitariaIndividual;
import io.publicprojects.espana_tarjeta_sanitaria_individual.ErrorKind;
import io.publicprojects.espana_tarjeta_sanitaria_individual.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("BBBB12345678", "\u00a7BBB12345678", "");
List<String> accepted = inputs.stream().filter(EspanaTarjetaSanitariaIndividual::isValid).toList();
assertEquals(List.of("BBBB12345678"), accepted);

long problems = inputs.stream().map(EspanaTarjetaSanitariaIndividual::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.espana_tarjeta_sanitaria_individual.EspanaTarjetaSanitariaIndividual;
import io.publicprojects.espana_tarjeta_sanitaria_individual.ErrorKind;
import io.publicprojects.espana_tarjeta_sanitaria_individual.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> EspanaTarjetaSanitariaIndividual.parse("\u00a7BBB12345678"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(EspanaTarjetaSanitariaIndividual.tryParse("\u00a7BBB12345678").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `BBBB12345678` | `Optional.empty()` |
| `00000000000000000000` | `Optional.of(ErrorKind.LENGTH)` |
| `§BBB12345678` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS code is 16 characters).

## Validation rules

Upper-case letters and digits. Each regional health service issues its own layout (the national CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is published, so only the characters and a length of 8 to 16 are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BBB12345678` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `00000000000000000000` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EspanaTarjetaSanitariaIndividual.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `EspanaTarjetaSanitariaIndividual.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `EspanaTarjetaSanitariaIndividual.compact(String) : String` | The normalized form that is validated and stored. |
| `EspanaTarjetaSanitariaIndividual` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `espana-tarjeta-sanitaria-individual` for every input.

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

- [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)
- [Specification](spec/index.md)
- Lily Design System `espana-tarjeta-sanitaria-individual-input` and `espana-tarjeta-sanitaria-individual-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
