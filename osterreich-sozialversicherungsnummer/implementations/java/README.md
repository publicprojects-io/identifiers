# osterreich-sozialversicherungsnummer-with-java

Validate the **Social Insurance Number (SVNR)** of **Austria** — Sozialversicherungsnummer (SVNR) (Österreich) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`osterreich-sozialversicherungsnummer`](https://github.com/publicprojects-io/osterreich-sozialversicherungsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

| | |
|---|---|
| Country | Austria (Österreich), ISO 3166 code `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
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
  <artifactId>osterreich-sozialversicherungsnummer-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:osterreich-sozialversicherungsnummer-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.osterreich_sozialversicherungsnummer` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer;

// A well-formed value passes.
OsterreichSozialversicherungsnummer.validate("1237 010180"); // Optional.empty
OsterreichSozialversicherungsnummer.isValid("1237 010180"); // true

// A malformed value fails with the rule it broke.
OsterreichSozialversicherungsnummer.validate("\u00a7237 010180"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer;
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind;
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "1237 010180";
if (OsterreichSozialversicherungsnummer.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(OsterreichSozialversicherungsnummer.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer;
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind;
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException;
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

Optional<ErrorKind> error = OsterreichSozialversicherungsnummer.validate("\u00a7237 010180");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer;
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind;
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

OsterreichSozialversicherungsnummer id = OsterreichSozialversicherungsnummer.parse("1237 010180");
assertEquals("1237010180", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer;
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind;
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("1237010180", OsterreichSozialversicherungsnummer.compact("1237 010180"));
```

### 5. Check many values at once

```java
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer;
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind;
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("1237 010180", "\u00a7237 010180", "");
List<String> accepted = inputs.stream().filter(OsterreichSozialversicherungsnummer::isValid).toList();
assertEquals(List.of("1237 010180"), accepted);

long problems = inputs.stream().map(OsterreichSozialversicherungsnummer::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.osterreich_sozialversicherungsnummer.OsterreichSozialversicherungsnummer;
import io.publicprojects.osterreich_sozialversicherungsnummer.ErrorKind;
import io.publicprojects.osterreich_sozialversicherungsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> OsterreichSozialversicherungsnummer.parse("\u00a7237 010180"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(OsterreichSozialversicherungsnummer.tryParse("\u00a7237 010180").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1237 010180` | `Optional.empty()` |
| `1238 010180` | `Optional.of(ErrorKind.CHECKSUM)` |
| `1237 320180` | `Optional.of(ErrorKind.DATE)` |
| `1237 01018` | `Optional.of(ErrorKind.LENGTH)` |
| `0237010180` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§237 010180` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Validation rules

Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§237 010180` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1237 01018` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0237010180` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `1237 320180` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1238 010180` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `OsterreichSozialversicherungsnummer.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `OsterreichSozialversicherungsnummer.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `OsterreichSozialversicherungsnummer.compact(String) : String` | The normalized form that is validated and stored. |
| `OsterreichSozialversicherungsnummer` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `osterreich-sozialversicherungsnummer` for every input.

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

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- [Specification](spec/index.md)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
