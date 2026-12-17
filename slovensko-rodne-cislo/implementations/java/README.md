# slovensko-rodne-cislo-with-java

Validate the **Birth Number / Personal Number** of **Slovakia** — Rodné číslo (RČ) (Slovensko) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`slovensko-rodne-cislo`](https://github.com/publicprojects-io/slovensko-rodne-cislo/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number distinguishing persons born on the same date, and X is a check digit such that the entire number is divisible by 11.

**Where to find it:** Birth certificate (rodný list), national ID card (občiansky preukaz), driving licence, and other personal documents.

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | Birth Number / Personal Number |
| Native name | Rodné číslo (RČ) |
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
  <artifactId>slovensko-rodne-cislo-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:slovensko-rodne-cislo-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.slovensko_rodne_cislo` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo;

// A well-formed value passes.
SlovenskoRodneCislo.validate("736028/5163"); // Optional.empty
SlovenskoRodneCislo.isValid("736028/5163"); // true

// A malformed value fails with the rule it broke.
SlovenskoRodneCislo.validate("\u00a736028/5163"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo;
import io.publicprojects.slovensko_rodne_cislo.ErrorKind;
import io.publicprojects.slovensko_rodne_cislo.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "736028/5163";
if (SlovenskoRodneCislo.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(SlovenskoRodneCislo.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo;
import io.publicprojects.slovensko_rodne_cislo.ErrorKind;
import io.publicprojects.slovensko_rodne_cislo.IdentifierException;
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

Optional<ErrorKind> error = SlovenskoRodneCislo.validate("\u00a736028/5163");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo;
import io.publicprojects.slovensko_rodne_cislo.ErrorKind;
import io.publicprojects.slovensko_rodne_cislo.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

SlovenskoRodneCislo id = SlovenskoRodneCislo.parse("736028/5163");
assertEquals("7360285163", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo;
import io.publicprojects.slovensko_rodne_cislo.ErrorKind;
import io.publicprojects.slovensko_rodne_cislo.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("7360285163", SlovenskoRodneCislo.compact("736028/5163"));
```

### 5. Check many values at once

```java
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo;
import io.publicprojects.slovensko_rodne_cislo.ErrorKind;
import io.publicprojects.slovensko_rodne_cislo.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("736028/5163", "\u00a736028/5163", "");
List<String> accepted = inputs.stream().filter(SlovenskoRodneCislo::isValid).toList();
assertEquals(List.of("736028/5163"), accepted);

long problems = inputs.stream().map(SlovenskoRodneCislo::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo;
import io.publicprojects.slovensko_rodne_cislo.ErrorKind;
import io.publicprojects.slovensko_rodne_cislo.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> SlovenskoRodneCislo.parse("\u00a736028/5163"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(SlovenskoRodneCislo.tryParse("\u00a736028/5163").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `736028/5163` | `Optional.empty()` |
| `710319/2745` | `Optional.empty()` |
| `535319/123` | `Optional.empty()` |
| `710319/2746` | `Optional.of(ErrorKind.CHECKSUM)` |
| `711319/2745` | `Optional.of(ErrorKind.DATE)` |
| `710319/123` | `Optional.of(ErrorKind.STRUCTURE)` |
| `71031927` | `Optional.of(ErrorKind.LENGTH)` |
| `530101/123` | `Optional.empty()` |
| `540101/123` | `Optional.of(ErrorKind.STRUCTURE)` |
| `047101/0012` | `Optional.empty()` |
| `800101/0040` | `Optional.empty()` |
| `010229/0016` | `Optional.of(ErrorKind.DATE)` |
| `736028/5164` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§36028/5163` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

10 digits in the form YYMMDDCCCX where MM is 01-12 for males and 51-62 for females; X is a check digit and the whole number is divisible by 11.

## Validation rules

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§36028/5163` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `71031927` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `710319/123` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `711319/2745` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `710319/2746` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SlovenskoRodneCislo.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `SlovenskoRodneCislo.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `SlovenskoRodneCislo.compact(String) : String` | The normalized form that is validated and stored. |
| `SlovenskoRodneCislo` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `slovensko-rodne-cislo` for every input.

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

- [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)
- [Specification](spec/index.md)
- Lily Design System `slovensko-rodne-cislo-input` and `slovensko-rodne-cislo-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
