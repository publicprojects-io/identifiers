# ukrayina-rnokpp-with-java

Validate the **Taxpayer Registration Card Number (RNOKPP)** of **Ukraine** — Реєстраційний номер облікової картки платника податків (РНОКПП) (Україна (Ukrayina)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`ukrayina-rnokpp`](https://github.com/publicprojects-io/ukrayina-rnokpp/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

**Where to find it:** Printed on the Taxpayer Registration Card (Картка платника податків) and required for employment, banking, and Ukraine's mandatory state social (including health) insurance records.

| | |
|---|---|
| Country | Ukraine (Україна (Ukrayina)), ISO 3166 code `UA` |
| Identifier | Taxpayer Registration Card Number (RNOKPP) |
| Native name | Реєстраційний номер облікової картки платника податків (РНОКПП) |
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
  <artifactId>ukrayina-rnokpp-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:ukrayina-rnokpp-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.ukrayina_rnokpp` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp;

// A well-formed value passes.
UkrayinaRnokpp.validate("3006321856"); // Optional.empty
UkrayinaRnokpp.isValid("3006321856"); // true

// A malformed value fails with the rule it broke.
UkrayinaRnokpp.validate("\u00a7006321856"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp;
import io.publicprojects.ukrayina_rnokpp.ErrorKind;
import io.publicprojects.ukrayina_rnokpp.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "3006321856";
if (UkrayinaRnokpp.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(UkrayinaRnokpp.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp;
import io.publicprojects.ukrayina_rnokpp.ErrorKind;
import io.publicprojects.ukrayina_rnokpp.IdentifierException;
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

Optional<ErrorKind> error = UkrayinaRnokpp.validate("\u00a7006321856");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp;
import io.publicprojects.ukrayina_rnokpp.ErrorKind;
import io.publicprojects.ukrayina_rnokpp.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

UkrayinaRnokpp id = UkrayinaRnokpp.parse("3006321856");
assertEquals("3006321856", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp;
import io.publicprojects.ukrayina_rnokpp.ErrorKind;
import io.publicprojects.ukrayina_rnokpp.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("3006321856", UkrayinaRnokpp.compact("3006321856"));
```

### 5. Check many values at once

```java
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp;
import io.publicprojects.ukrayina_rnokpp.ErrorKind;
import io.publicprojects.ukrayina_rnokpp.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("3006321856", "\u00a7006321856", "");
List<String> accepted = inputs.stream().filter(UkrayinaRnokpp::isValid).toList();
assertEquals(List.of("3006321856"), accepted);

long problems = inputs.stream().map(UkrayinaRnokpp::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.ukrayina_rnokpp.UkrayinaRnokpp;
import io.publicprojects.ukrayina_rnokpp.ErrorKind;
import io.publicprojects.ukrayina_rnokpp.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> UkrayinaRnokpp.parse("\u00a7006321856"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(UkrayinaRnokpp.tryParse("\u00a7006321856").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3006321856` | `Optional.empty()` |
| `300632185` | `Optional.of(ErrorKind.LENGTH)` |
| `0006321856` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§006321856` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

## Validation rules

Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§006321856` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `300632185` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0006321856` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UkrayinaRnokpp.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `UkrayinaRnokpp.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `UkrayinaRnokpp.compact(String) : String` | The normalized form that is validated and stored. |
| `UkrayinaRnokpp` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `ukrayina-rnokpp` for every input.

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

- [Taxpayer Identification Number#Ukraine](https://en.wikipedia.org/wiki/Taxpayer_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-input` and `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
