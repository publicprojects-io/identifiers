# eire-individual-health-identifier-with-java

Validate the **Individual Health Identifier (IHI)** of **Eire** — Individual Health Identifier (IHI) (Éire / Eire) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`eire-individual-health-identifier`](https://github.com/publicprojects-io/eire-individual-health-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

**Where to find it:** HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

| | |
|---|---|
| Country | Eire (Éire / Eire), ISO 3166 code `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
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
  <artifactId>eire-individual-health-identifier-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:eire-individual-health-identifier-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.eire_individual_health_identifier` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier;

// A well-formed value passes.
EireIndividualHealthIdentifier.validate("1234567890"); // Optional.empty
EireIndividualHealthIdentifier.isValid("1234567890"); // true

// A malformed value fails with the rule it broke.
EireIndividualHealthIdentifier.validate("\u00a7234567890"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier;
import io.publicprojects.eire_individual_health_identifier.ErrorKind;
import io.publicprojects.eire_individual_health_identifier.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "1234567890";
if (EireIndividualHealthIdentifier.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(EireIndividualHealthIdentifier.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier;
import io.publicprojects.eire_individual_health_identifier.ErrorKind;
import io.publicprojects.eire_individual_health_identifier.IdentifierException;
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

Optional<ErrorKind> error = EireIndividualHealthIdentifier.validate("\u00a7234567890");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier;
import io.publicprojects.eire_individual_health_identifier.ErrorKind;
import io.publicprojects.eire_individual_health_identifier.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

EireIndividualHealthIdentifier id = EireIndividualHealthIdentifier.parse("1234567890");
assertEquals("1234567890", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier;
import io.publicprojects.eire_individual_health_identifier.ErrorKind;
import io.publicprojects.eire_individual_health_identifier.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("1234567890", EireIndividualHealthIdentifier.compact("1234567890"));
```

### 5. Check many values at once

```java
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier;
import io.publicprojects.eire_individual_health_identifier.ErrorKind;
import io.publicprojects.eire_individual_health_identifier.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("1234567890", "\u00a7234567890", "");
List<String> accepted = inputs.stream().filter(EireIndividualHealthIdentifier::isValid).toList();
assertEquals(List.of("1234567890"), accepted);

long problems = inputs.stream().map(EireIndividualHealthIdentifier::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.eire_individual_health_identifier.EireIndividualHealthIdentifier;
import io.publicprojects.eire_individual_health_identifier.ErrorKind;
import io.publicprojects.eire_individual_health_identifier.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> EireIndividualHealthIdentifier.parse("\u00a7234567890"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(EireIndividualHealthIdentifier.tryParse("\u00a7234567890").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234567890` | `Optional.empty()` |
| `123456789` | `Optional.of(ErrorKind.LENGTH)` |
| `§234567890` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Validation rules

Ten digits. The Health Service Executive does not publish a check algorithm.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234567890` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EireIndividualHealthIdentifier.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `EireIndividualHealthIdentifier.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `EireIndividualHealthIdentifier.compact(String) : String` | The normalized form that is validated and stored. |
| `EireIndividualHealthIdentifier` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `eire-individual-health-identifier` for every input.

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

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- [Specification](spec/index.md)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
