# bharat-ayushman-bharat-health-account-number-with-java

Validate the **Ayushman Bharat Health Account (ABHA) Number** of **India** — आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) (भारत (Bhārat)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`bharat-ayushman-bharat-health-account-number`](https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

**Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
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
  <artifactId>bharat-ayushman-bharat-health-account-number-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:bharat-ayushman-bharat-health-account-number-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.bharat_ayushman_bharat_health_account_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber;

// A well-formed value passes.
BharatAyushmanBharatHealthAccountNumber.validate("12-3456-7890-1234"); // Optional.empty
BharatAyushmanBharatHealthAccountNumber.isValid("12-3456-7890-1234"); // true

// A malformed value fails with the rule it broke.
BharatAyushmanBharatHealthAccountNumber.validate("\u00a72-3456-7890-1234"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "12-3456-7890-1234";
if (BharatAyushmanBharatHealthAccountNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(BharatAyushmanBharatHealthAccountNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException;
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

Optional<ErrorKind> error = BharatAyushmanBharatHealthAccountNumber.validate("\u00a72-3456-7890-1234");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

BharatAyushmanBharatHealthAccountNumber id = BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234");
assertEquals("12345678901234", id.value());
assertEquals("stored 14 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("12345678901234", BharatAyushmanBharatHealthAccountNumber.compact("12-3456-7890-1234"));
```

### 5. Check many values at once

```java
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("12-3456-7890-1234", "\u00a72-3456-7890-1234", "");
List<String> accepted = inputs.stream().filter(BharatAyushmanBharatHealthAccountNumber::isValid).toList();
assertEquals(List.of("12-3456-7890-1234"), accepted);

long problems = inputs.stream().map(BharatAyushmanBharatHealthAccountNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.bharat_ayushman_bharat_health_account_number.BharatAyushmanBharatHealthAccountNumber;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.ErrorKind;
import io.publicprojects.bharat_ayushman_bharat_health_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> BharatAyushmanBharatHealthAccountNumber.parse("\u00a72-3456-7890-1234"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(BharatAyushmanBharatHealthAccountNumber.tryParse("\u00a72-3456-7890-1234").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `Optional.empty()` |
| `1234567890123` | `Optional.of(ErrorKind.LENGTH)` |
| `§2-3456-7890-1234` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Validation rules

Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2-3456-7890-1234` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BharatAyushmanBharatHealthAccountNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `BharatAyushmanBharatHealthAccountNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `BharatAyushmanBharatHealthAccountNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `BharatAyushmanBharatHealthAccountNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `bharat-ayushman-bharat-health-account-number` for every input.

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

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- [Specification](spec/index.md)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
