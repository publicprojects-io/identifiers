# romania-cod-numeric-personal-with-java

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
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
  <artifactId>romania-cod-numeric-personal-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:romania-cod-numeric-personal-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.romania_cod_numeric_personal` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal;

// A well-formed value passes.
RomaniaCodNumericPersonal.validate("1800101221144"); // Optional.empty
RomaniaCodNumericPersonal.isValid("1800101221144"); // true

// A malformed value fails with the rule it broke.
RomaniaCodNumericPersonal.validate("\u00a7800101221144"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal;
import io.publicprojects.romania_cod_numeric_personal.ErrorKind;
import io.publicprojects.romania_cod_numeric_personal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "1800101221144";
if (RomaniaCodNumericPersonal.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(RomaniaCodNumericPersonal.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal;
import io.publicprojects.romania_cod_numeric_personal.ErrorKind;
import io.publicprojects.romania_cod_numeric_personal.IdentifierException;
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

Optional<ErrorKind> error = RomaniaCodNumericPersonal.validate("\u00a7800101221144");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal;
import io.publicprojects.romania_cod_numeric_personal.ErrorKind;
import io.publicprojects.romania_cod_numeric_personal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

RomaniaCodNumericPersonal id = RomaniaCodNumericPersonal.parse("1800101221144");
assertEquals("1800101221144", id.value());
assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal;
import io.publicprojects.romania_cod_numeric_personal.ErrorKind;
import io.publicprojects.romania_cod_numeric_personal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("1800101221144", RomaniaCodNumericPersonal.compact("1800101221144"));
```

### 5. Check many values at once

```java
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal;
import io.publicprojects.romania_cod_numeric_personal.ErrorKind;
import io.publicprojects.romania_cod_numeric_personal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("1800101221144", "\u00a7800101221144", "");
List<String> accepted = inputs.stream().filter(RomaniaCodNumericPersonal::isValid).toList();
assertEquals(List.of("1800101221144"), accepted);

long problems = inputs.stream().map(RomaniaCodNumericPersonal::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal;
import io.publicprojects.romania_cod_numeric_personal.ErrorKind;
import io.publicprojects.romania_cod_numeric_personal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> RomaniaCodNumericPersonal.parse("\u00a7800101221144"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(RomaniaCodNumericPersonal.tryParse("\u00a7800101221144").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1800101221144` | `Optional.empty()` |
| `1800101221145` | `Optional.of(ErrorKind.CHECKSUM)` |
| `1800101991144` | `Optional.of(ErrorKind.STRUCTURE)` |
| `1800231221144` | `Optional.of(ErrorKind.DATE)` |
| `180010122114` | `Optional.of(ErrorKind.LENGTH)` |
| `180010122114x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `5000229510010` | `Optional.empty()` |
| `7990229010012` | `Optional.empty()` |
| `1800101010041` | `Optional.empty()` |
| `0800101221144` | `Optional.of(ErrorKind.STRUCTURE)` |
| `1800101471144` | `Optional.of(ErrorKind.STRUCTURE)` |
| `3000229010010` | `Optional.of(ErrorKind.DATE)` |
| `§800101221144` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Validation rules

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `180010122114x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `180010122114` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1800101991144` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `1800231221144` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1800101221145` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RomaniaCodNumericPersonal.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `RomaniaCodNumericPersonal.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `RomaniaCodNumericPersonal.compact(String) : String` | The normalized form that is validated and stored. |
| `RomaniaCodNumericPersonal` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `romania-cod-numeric-personal` for every input.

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

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- [Specification](spec/index.md)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
