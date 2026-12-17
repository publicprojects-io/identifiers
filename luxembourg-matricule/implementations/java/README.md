# luxembourg-matricule-with-java

Validate the **National Identification Number (Matricule)** of **Luxembourg** — Numéro d'Identification Nationale (Matricule) (Luxembourg) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`luxembourg-matricule`](https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

| | |
|---|---|
| Country | Luxembourg, ISO 3166 code `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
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
  <artifactId>luxembourg-matricule-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:luxembourg-matricule-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.luxembourg_matricule` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule;

// A well-formed value passes.
LuxembourgMatricule.validate("1893 1201 05732"); // Optional.empty
LuxembourgMatricule.isValid("1893 1201 05732"); // true

// A malformed value fails with the rule it broke.
LuxembourgMatricule.validate("\u00a7893 1201 05732"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule;
import io.publicprojects.luxembourg_matricule.ErrorKind;
import io.publicprojects.luxembourg_matricule.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "1893 1201 05732";
if (LuxembourgMatricule.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(LuxembourgMatricule.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule;
import io.publicprojects.luxembourg_matricule.ErrorKind;
import io.publicprojects.luxembourg_matricule.IdentifierException;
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

Optional<ErrorKind> error = LuxembourgMatricule.validate("\u00a7893 1201 05732");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule;
import io.publicprojects.luxembourg_matricule.ErrorKind;
import io.publicprojects.luxembourg_matricule.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

LuxembourgMatricule id = LuxembourgMatricule.parse("1893 1201 05732");
assertEquals("1893120105732", id.value());
assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule;
import io.publicprojects.luxembourg_matricule.ErrorKind;
import io.publicprojects.luxembourg_matricule.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("1893120105732", LuxembourgMatricule.compact("1893 1201 05732"));
```

### 5. Check many values at once

```java
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule;
import io.publicprojects.luxembourg_matricule.ErrorKind;
import io.publicprojects.luxembourg_matricule.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("1893 1201 05732", "\u00a7893 1201 05732", "");
List<String> accepted = inputs.stream().filter(LuxembourgMatricule::isValid).toList();
assertEquals(List.of("1893 1201 05732"), accepted);

long problems = inputs.stream().map(LuxembourgMatricule::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule;
import io.publicprojects.luxembourg_matricule.ErrorKind;
import io.publicprojects.luxembourg_matricule.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> LuxembourgMatricule.parse("\u00a7893 1201 05732"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(LuxembourgMatricule.tryParse("\u00a7893 1201 05732").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1893 1201 05732` | `Optional.empty()` |
| `1893120105742` | `Optional.of(ErrorKind.CHECKSUM)` |
| `1893120105733` | `Optional.of(ErrorKind.CHECKSUM)` |
| `1893130105732` | `Optional.of(ErrorKind.DATE)` |
| `189312010573` | `Optional.of(ErrorKind.LENGTH)` |
| `§893 1201 05732` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Validation rules

Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§893 1201 05732` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `189312010573` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `1893130105732` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1893120105742` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LuxembourgMatricule.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `LuxembourgMatricule.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `LuxembourgMatricule.compact(String) : String` | The normalized form that is validated and stored. |
| `LuxembourgMatricule` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `luxembourg-matricule` for every input.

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

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- [Specification](spec/index.md)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
