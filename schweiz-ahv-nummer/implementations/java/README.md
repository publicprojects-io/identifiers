# schweiz-ahv-nummer-with-java

Validate the **Swiss Social Security Number (AHV/AVS Number)** of **Switzerland** — AHV-Nummer / Numéro AVS (Schweiz / Suisse / Svizzera) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`schweiz-ahv-nummer`](https://github.com/publicprojects-io/schweiz-ahv-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

**Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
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
  <artifactId>schweiz-ahv-nummer-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:schweiz-ahv-nummer-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.schweiz_ahv_nummer` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.schweiz_ahv_nummer.SchweizAhvNummer;

// A well-formed value passes.
SchweizAhvNummer.validate("756.9217.0769.85"); // Optional.empty
SchweizAhvNummer.isValid("756.9217.0769.85"); // true

// A malformed value fails with the rule it broke.
SchweizAhvNummer.validate("\u00a756.9217.0769.85"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.schweiz_ahv_nummer.SchweizAhvNummer;
import io.publicprojects.schweiz_ahv_nummer.ErrorKind;
import io.publicprojects.schweiz_ahv_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "756.9217.0769.85";
if (SchweizAhvNummer.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(SchweizAhvNummer.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.schweiz_ahv_nummer.SchweizAhvNummer;
import io.publicprojects.schweiz_ahv_nummer.ErrorKind;
import io.publicprojects.schweiz_ahv_nummer.IdentifierException;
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

Optional<ErrorKind> error = SchweizAhvNummer.validate("\u00a756.9217.0769.85");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.schweiz_ahv_nummer.SchweizAhvNummer;
import io.publicprojects.schweiz_ahv_nummer.ErrorKind;
import io.publicprojects.schweiz_ahv_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

SchweizAhvNummer id = SchweizAhvNummer.parse("756.9217.0769.85");
assertEquals("7569217076985", id.value());
assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.schweiz_ahv_nummer.SchweizAhvNummer;
import io.publicprojects.schweiz_ahv_nummer.ErrorKind;
import io.publicprojects.schweiz_ahv_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("7569217076985", SchweizAhvNummer.compact("756.9217.0769.85"));
```

### 5. Check many values at once

```java
import io.publicprojects.schweiz_ahv_nummer.SchweizAhvNummer;
import io.publicprojects.schweiz_ahv_nummer.ErrorKind;
import io.publicprojects.schweiz_ahv_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("756.9217.0769.85", "\u00a756.9217.0769.85", "");
List<String> accepted = inputs.stream().filter(SchweizAhvNummer::isValid).toList();
assertEquals(List.of("756.9217.0769.85"), accepted);

long problems = inputs.stream().map(SchweizAhvNummer::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.schweiz_ahv_nummer.SchweizAhvNummer;
import io.publicprojects.schweiz_ahv_nummer.ErrorKind;
import io.publicprojects.schweiz_ahv_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> SchweizAhvNummer.parse("\u00a756.9217.0769.85"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(SchweizAhvNummer.tryParse("\u00a756.9217.0769.85").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `756.9217.0769.85` | `Optional.empty()` |
| `756.9217.0769.84` | `Optional.of(ErrorKind.CHECKSUM)` |
| `757.9217.0769.85` | `Optional.of(ErrorKind.STRUCTURE)` |
| `756.9217.0769.8` | `Optional.of(ErrorKind.LENGTH)` |
| `756.9217.0769.8x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `756.9217.0706.00` | `Optional.empty()` |
| `755.9217.0769.85` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§56.9217.0769.85` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Validation rules

Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `756.9217.0769.8x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `756.9217.0769.8` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `757.9217.0769.85` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `756.9217.0769.84` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SchweizAhvNummer.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `SchweizAhvNummer.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `SchweizAhvNummer.compact(String) : String` | The normalized form that is validated and stored. |
| `SchweizAhvNummer` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `schweiz-ahv-nummer` for every input.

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

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- [Specification](spec/index.md)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
