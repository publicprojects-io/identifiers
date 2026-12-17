# united-kingdom-national-health-service-number-with-java

Validate the **National Health Service (NHS) Number** of **United Kingdom** in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`united-kingdom-national-health-service-number`](https://github.com/publicprojects-io/united-kingdom-national-health-service-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

**Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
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
  <artifactId>united-kingdom-national-health-service-number-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:united-kingdom-national-health-service-number-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.united_kingdom_national_health_service_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber;

// A well-formed value passes.
UnitedKingdomNationalHealthServiceNumber.validate("943 476 5919"); // Optional.empty
UnitedKingdomNationalHealthServiceNumber.isValid("943 476 5919"); // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalHealthServiceNumber.validate("\u00a743 476 5919"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber;
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind;
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "943 476 5919";
if (UnitedKingdomNationalHealthServiceNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(UnitedKingdomNationalHealthServiceNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber;
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind;
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException;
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

Optional<ErrorKind> error = UnitedKingdomNationalHealthServiceNumber.validate("\u00a743 476 5919");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber;
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind;
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

UnitedKingdomNationalHealthServiceNumber id = UnitedKingdomNationalHealthServiceNumber.parse("943 476 5919");
assertEquals("9434765919", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber;
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind;
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("9434765919", UnitedKingdomNationalHealthServiceNumber.compact("943 476 5919"));
```

### 5. Check many values at once

```java
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber;
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind;
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("943 476 5919", "\u00a743 476 5919", "");
List<String> accepted = inputs.stream().filter(UnitedKingdomNationalHealthServiceNumber::isValid).toList();
assertEquals(List.of("943 476 5919"), accepted);

long problems = inputs.stream().map(UnitedKingdomNationalHealthServiceNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber;
import io.publicprojects.united_kingdom_national_health_service_number.ErrorKind;
import io.publicprojects.united_kingdom_national_health_service_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> UnitedKingdomNationalHealthServiceNumber.parse("\u00a743 476 5919"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(UnitedKingdomNationalHealthServiceNumber.tryParse("\u00a743 476 5919").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `Optional.empty()` |
| `9434765919` | `Optional.empty()` |
| `943 476 5900` | `Optional.empty()` |
| `999 999 9999` | `Optional.empty()` |
| `943 476 5918` | `Optional.of(ErrorKind.CHECKSUM)` |
| `943 476 5960` | `Optional.of(ErrorKind.CHECKSUM)` |
| `943 476 591` | `Optional.of(ErrorKind.LENGTH)` |
| `943 476 59190` | `Optional.of(ErrorKind.LENGTH)` |
| `943 476 591X` | `Optional.of(ErrorKind.CHARACTERS)` |
| (empty string) | `Optional.of(ErrorKind.CHARACTERS)` |
| `9434765080` | `Optional.empty()` |
| `9434765030` | `Optional.of(ErrorKind.CHECKSUM)` |
| `9434765918` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§43 476 5919` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `943 476 591` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalHealthServiceNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `UnitedKingdomNationalHealthServiceNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalHealthServiceNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalHealthServiceNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-health-service-number` for every input.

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

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
