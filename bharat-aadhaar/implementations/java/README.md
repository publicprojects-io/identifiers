# bharat-aadhaar-with-java

Validate the **Aadhaar** of **India** — आधार (Aadhaar) (भारत (Bhārat)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`bharat-aadhaar`](https://github.com/publicprojects-io/bharat-aadhaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI); increasingly required to enrol in government health schemes such as Ayushman Bharat.

**Where to find it:** Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through the mAadhaar app and UIDAI's online portal.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Aadhaar |
| Native name | आधार (Aadhaar) |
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
  <artifactId>bharat-aadhaar-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:bharat-aadhaar-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.bharat_aadhaar` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.bharat_aadhaar.BharatAadhaar;

// A well-formed value passes.
BharatAadhaar.validate("2341 2341 2346"); // Optional.empty
BharatAadhaar.isValid("2341 2341 2346"); // true

// A malformed value fails with the rule it broke.
BharatAadhaar.validate("\u00a7341 2341 2346"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.bharat_aadhaar.BharatAadhaar;
import io.publicprojects.bharat_aadhaar.ErrorKind;
import io.publicprojects.bharat_aadhaar.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "2341 2341 2346";
if (BharatAadhaar.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(BharatAadhaar.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.bharat_aadhaar.BharatAadhaar;
import io.publicprojects.bharat_aadhaar.ErrorKind;
import io.publicprojects.bharat_aadhaar.IdentifierException;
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

Optional<ErrorKind> error = BharatAadhaar.validate("\u00a7341 2341 2346");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.bharat_aadhaar.BharatAadhaar;
import io.publicprojects.bharat_aadhaar.ErrorKind;
import io.publicprojects.bharat_aadhaar.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

BharatAadhaar id = BharatAadhaar.parse("2341 2341 2346");
assertEquals("234123412346", id.value());
assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.bharat_aadhaar.BharatAadhaar;
import io.publicprojects.bharat_aadhaar.ErrorKind;
import io.publicprojects.bharat_aadhaar.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("234123412346", BharatAadhaar.compact("2341 2341 2346"));
```

### 5. Check many values at once

```java
import io.publicprojects.bharat_aadhaar.BharatAadhaar;
import io.publicprojects.bharat_aadhaar.ErrorKind;
import io.publicprojects.bharat_aadhaar.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("2341 2341 2346", "\u00a7341 2341 2346", "");
List<String> accepted = inputs.stream().filter(BharatAadhaar::isValid).toList();
assertEquals(List.of("2341 2341 2346"), accepted);

long problems = inputs.stream().map(BharatAadhaar::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.bharat_aadhaar.BharatAadhaar;
import io.publicprojects.bharat_aadhaar.ErrorKind;
import io.publicprojects.bharat_aadhaar.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> BharatAadhaar.parse("\u00a7341 2341 2346"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(BharatAadhaar.tryParse("\u00a7341 2341 2346").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2341 2341 2346` | `Optional.empty()` |
| `2345678901` | `Optional.of(ErrorKind.LENGTH)` |
| `23456789012x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `1341 2341 2346` | `Optional.of(ErrorKind.STRUCTURE)` |
| `2341 2341 2345` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§341 2341 2346` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

## Validation rules

Twelve digits, the first 2 to 9, the last a Verhoeff check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `23456789012x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `2345678901` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1341 2341 2346` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `2341 2341 2345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BharatAadhaar.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `BharatAadhaar.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `BharatAadhaar.compact(String) : String` | The normalized form that is validated and stored. |
| `BharatAadhaar` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `bharat-aadhaar` for every input.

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

- [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)
- [Specification](spec/index.md)
- Lily Design System `bharat-aadhaar-input` and `bharat-aadhaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
