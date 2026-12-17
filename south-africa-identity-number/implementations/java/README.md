# south-africa-identity-number-with-java

Validate the **South African Identity Number** of **South Africa** in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`south-africa-identity-number`](https://github.com/publicprojects-io/south-africa-identity-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

**Where to find it:** Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

| | |
|---|---|
| Country | South Africa, ISO 3166 code `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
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
  <artifactId>south-africa-identity-number-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:south-africa-identity-number-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.south_africa_identity_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber;

// A well-formed value passes.
SouthAfricaIdentityNumber.validate("8001015009087"); // Optional.empty
SouthAfricaIdentityNumber.isValid("8001015009087"); // true

// A malformed value fails with the rule it broke.
SouthAfricaIdentityNumber.validate("\u00a7001015009087"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber;
import io.publicprojects.south_africa_identity_number.ErrorKind;
import io.publicprojects.south_africa_identity_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "8001015009087";
if (SouthAfricaIdentityNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(SouthAfricaIdentityNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber;
import io.publicprojects.south_africa_identity_number.ErrorKind;
import io.publicprojects.south_africa_identity_number.IdentifierException;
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

Optional<ErrorKind> error = SouthAfricaIdentityNumber.validate("\u00a7001015009087");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber;
import io.publicprojects.south_africa_identity_number.ErrorKind;
import io.publicprojects.south_africa_identity_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

SouthAfricaIdentityNumber id = SouthAfricaIdentityNumber.parse("8001015009087");
assertEquals("8001015009087", id.value());
assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber;
import io.publicprojects.south_africa_identity_number.ErrorKind;
import io.publicprojects.south_africa_identity_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("8001015009087", SouthAfricaIdentityNumber.compact("8001015009087"));
```

### 5. Check many values at once

```java
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber;
import io.publicprojects.south_africa_identity_number.ErrorKind;
import io.publicprojects.south_africa_identity_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("8001015009087", "\u00a7001015009087", "");
List<String> accepted = inputs.stream().filter(SouthAfricaIdentityNumber::isValid).toList();
assertEquals(List.of("8001015009087"), accepted);

long problems = inputs.stream().map(SouthAfricaIdentityNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.south_africa_identity_number.SouthAfricaIdentityNumber;
import io.publicprojects.south_africa_identity_number.ErrorKind;
import io.publicprojects.south_africa_identity_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> SouthAfricaIdentityNumber.parse("\u00a7001015009087"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(SouthAfricaIdentityNumber.tryParse("\u00a7001015009087").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8001015009087` | `Optional.empty()` |
| `8001015009086` | `Optional.of(ErrorKind.CHECKSUM)` |
| `8013015009087` | `Optional.of(ErrorKind.DATE)` |
| `800101500908` | `Optional.of(ErrorKind.LENGTH)` |
| `800101500908x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `8001015009287` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§001015009087` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit, and a Luhn check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101500908x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `800101500908` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `8013015009087` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `8001015009287` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8001015009086` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SouthAfricaIdentityNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `SouthAfricaIdentityNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `SouthAfricaIdentityNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `SouthAfricaIdentityNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `south-africa-identity-number` for every input.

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

- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)
- [Specification](spec/index.md)
- Lily Design System `south-africa-identity-number-input` and `south-africa-identity-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
