# pakistan-computerized-national-identity-card-with-java

Validate the **Computerized National Identity Card Number (CNIC)** of **Pakistan** — قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) (پاکستان (Pākistān)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`pakistan-computerized-national-identity-card`](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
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
  <artifactId>pakistan-computerized-national-identity-card-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:pakistan-computerized-national-identity-card-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.pakistan_computerized_national_identity_card` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard;

// A well-formed value passes.
PakistanComputerizedNationalIdentityCard.validate("35202-1234567-1"); // Optional.empty
PakistanComputerizedNationalIdentityCard.isValid("35202-1234567-1"); // true

// A malformed value fails with the rule it broke.
PakistanComputerizedNationalIdentityCard.validate("\u00a75202-1234567-1"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard;
import io.publicprojects.pakistan_computerized_national_identity_card.ErrorKind;
import io.publicprojects.pakistan_computerized_national_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "35202-1234567-1";
if (PakistanComputerizedNationalIdentityCard.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(PakistanComputerizedNationalIdentityCard.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard;
import io.publicprojects.pakistan_computerized_national_identity_card.ErrorKind;
import io.publicprojects.pakistan_computerized_national_identity_card.IdentifierException;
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

Optional<ErrorKind> error = PakistanComputerizedNationalIdentityCard.validate("\u00a75202-1234567-1");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard;
import io.publicprojects.pakistan_computerized_national_identity_card.ErrorKind;
import io.publicprojects.pakistan_computerized_national_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

PakistanComputerizedNationalIdentityCard id = PakistanComputerizedNationalIdentityCard.parse("35202-1234567-1");
assertEquals("3520212345671", id.value());
assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard;
import io.publicprojects.pakistan_computerized_national_identity_card.ErrorKind;
import io.publicprojects.pakistan_computerized_national_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("3520212345671", PakistanComputerizedNationalIdentityCard.compact("35202-1234567-1"));
```

### 5. Check many values at once

```java
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard;
import io.publicprojects.pakistan_computerized_national_identity_card.ErrorKind;
import io.publicprojects.pakistan_computerized_national_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("35202-1234567-1", "\u00a75202-1234567-1", "");
List<String> accepted = inputs.stream().filter(PakistanComputerizedNationalIdentityCard::isValid).toList();
assertEquals(List.of("35202-1234567-1"), accepted);

long problems = inputs.stream().map(PakistanComputerizedNationalIdentityCard::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard;
import io.publicprojects.pakistan_computerized_national_identity_card.ErrorKind;
import io.publicprojects.pakistan_computerized_national_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> PakistanComputerizedNationalIdentityCard.parse("\u00a75202-1234567-1"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(PakistanComputerizedNationalIdentityCard.tryParse("\u00a75202-1234567-1").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `35202-1234567-1` | `Optional.empty()` |
| `352021234567` | `Optional.of(ErrorKind.LENGTH)` |
| `0520212345671` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§5202-1234567-1` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

## Validation rules

Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§5202-1234567-1` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `352021234567` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0520212345671` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PakistanComputerizedNationalIdentityCard.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `PakistanComputerizedNationalIdentityCard.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `PakistanComputerizedNationalIdentityCard.compact(String) : String` | The normalized form that is validated and stored. |
| `PakistanComputerizedNationalIdentityCard` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `pakistan-computerized-national-identity-card` for every input.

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

- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `pakistan-computerized-national-identity-card-input` and `pakistan-computerized-national-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
