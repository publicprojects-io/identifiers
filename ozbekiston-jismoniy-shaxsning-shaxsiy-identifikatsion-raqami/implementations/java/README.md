# ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-java

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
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
  <artifactId>ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;

// A well-formed value passes.
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("31234567890123"); // Optional.empty
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid("31234567890123"); // true

// A malformed value fails with the rule it broke.
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("\u00a71234567890123"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.ErrorKind;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "31234567890123";
if (OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.ErrorKind;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.IdentifierException;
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

Optional<ErrorKind> error = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("\u00a71234567890123");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.ErrorKind;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami id = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("31234567890123");
assertEquals("31234567890123", id.value());
assertEquals("stored 14 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.ErrorKind;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("31234567890123", OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact("31234567890123"));
```

### 5. Check many values at once

```java
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.ErrorKind;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("31234567890123", "\u00a71234567890123", "");
List<String> accepted = inputs.stream().filter(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::isValid).toList();
assertEquals(List.of("31234567890123"), accepted);

long problems = inputs.stream().map(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.ErrorKind;
import io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("\u00a71234567890123"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.tryParse("\u00a71234567890123").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `31234567890123` | `Optional.empty()` |
| `3123456789012` | `Optional.of(ErrorKind.LENGTH)` |
| `01234567890123` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§1234567890123` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `3123456789012` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact(String) : String` | The normalized form that is validated and stored. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` for every input.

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

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
