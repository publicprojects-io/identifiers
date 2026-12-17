# uganda-national-identification-number-with-java

Validate the **National Identification Number (NIN)** of **Uganda** in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`uganda-national-identification-number`](https://github.com/publicprojects-io/uganda-national-identification-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

**Where to find it:** Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

| | |
|---|---|
| Country | Uganda, ISO 3166 code `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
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
  <artifactId>uganda-national-identification-number-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:uganda-national-identification-number-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.uganda_national_identification_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber;

// A well-formed value passes.
UgandaNationalIdentificationNumber.validate("CM90123456ABCD"); // Optional.empty
UgandaNationalIdentificationNumber.isValid("CM90123456ABCD"); // true

// A malformed value fails with the rule it broke.
UgandaNationalIdentificationNumber.validate("\u00a7M90123456ABCD"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber;
import io.publicprojects.uganda_national_identification_number.ErrorKind;
import io.publicprojects.uganda_national_identification_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "CM90123456ABCD";
if (UgandaNationalIdentificationNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(UgandaNationalIdentificationNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber;
import io.publicprojects.uganda_national_identification_number.ErrorKind;
import io.publicprojects.uganda_national_identification_number.IdentifierException;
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

Optional<ErrorKind> error = UgandaNationalIdentificationNumber.validate("\u00a7M90123456ABCD");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber;
import io.publicprojects.uganda_national_identification_number.ErrorKind;
import io.publicprojects.uganda_national_identification_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

UgandaNationalIdentificationNumber id = UgandaNationalIdentificationNumber.parse("CM90123456ABCD");
assertEquals("CM90123456ABCD", id.value());
assertEquals("stored 14 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber;
import io.publicprojects.uganda_national_identification_number.ErrorKind;
import io.publicprojects.uganda_national_identification_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("CM90123456ABCD", UgandaNationalIdentificationNumber.compact("CM90123456ABCD"));
```

### 5. Check many values at once

```java
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber;
import io.publicprojects.uganda_national_identification_number.ErrorKind;
import io.publicprojects.uganda_national_identification_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("CM90123456ABCD", "\u00a7M90123456ABCD", "");
List<String> accepted = inputs.stream().filter(UgandaNationalIdentificationNumber::isValid).toList();
assertEquals(List.of("CM90123456ABCD"), accepted);

long problems = inputs.stream().map(UgandaNationalIdentificationNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber;
import io.publicprojects.uganda_national_identification_number.ErrorKind;
import io.publicprojects.uganda_national_identification_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> UgandaNationalIdentificationNumber.parse("\u00a7M90123456ABCD"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(UgandaNationalIdentificationNumber.tryParse("\u00a7M90123456ABCD").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `CM90123456ABCD` | `Optional.empty()` |
| `CM90123456ABC` | `Optional.of(ErrorKind.LENGTH)` |
| `C190123456ABCD` | `Optional.of(ErrorKind.STRUCTURE)` |
| `CM9012345AABCD` | `Optional.of(ErrorKind.STRUCTURE)` |
| `CF85012345678X` | `Optional.empty()` |
| `§M90123456ABCD` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

## Validation rules

Fourteen characters issued by the National Identification and Registration Authority: two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§M90123456ABCD` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `CM90123456ABC` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `C190123456ABCD` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UgandaNationalIdentificationNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `UgandaNationalIdentificationNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `UgandaNationalIdentificationNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `UgandaNationalIdentificationNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `uganda-national-identification-number` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `uganda-national-identification-number-input` and `uganda-national-identification-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
