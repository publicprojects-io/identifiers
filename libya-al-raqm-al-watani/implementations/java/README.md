# libya-al-raqm-al-watani-with-java

Validate the **National Number** of **Libya** — الرقم الوطني (al-Raqm al-Waṭanī) (ليبيا (Lībiyā)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`libya-al-raqm-al-watani`](https://github.com/publicprojects-io/libya-al-raqm-al-watani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

**Where to find it:** Printed on the family book, birth certificate and passport, and asked for by salary, banking and civil registry services.

| | |
|---|---|
| Country | Libya (ليبيا (Lībiyā)), ISO 3166 code `LY` |
| Identifier | National Number |
| Native name | الرقم الوطني (al-Raqm al-Waṭanī) |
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
  <artifactId>libya-al-raqm-al-watani-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:libya-al-raqm-al-watani-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.libya_al_raqm_al_watani` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.libya_al_raqm_al_watani.LibyaAlRaqmAlWatani;

// A well-formed value passes.
LibyaAlRaqmAlWatani.validate("119800012345"); // Optional.empty
LibyaAlRaqmAlWatani.isValid("119800012345"); // true

// A malformed value fails with the rule it broke.
LibyaAlRaqmAlWatani.validate("\u00a719800012345"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.libya_al_raqm_al_watani.LibyaAlRaqmAlWatani;
import io.publicprojects.libya_al_raqm_al_watani.ErrorKind;
import io.publicprojects.libya_al_raqm_al_watani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "119800012345";
if (LibyaAlRaqmAlWatani.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(LibyaAlRaqmAlWatani.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.libya_al_raqm_al_watani.LibyaAlRaqmAlWatani;
import io.publicprojects.libya_al_raqm_al_watani.ErrorKind;
import io.publicprojects.libya_al_raqm_al_watani.IdentifierException;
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

Optional<ErrorKind> error = LibyaAlRaqmAlWatani.validate("\u00a719800012345");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.libya_al_raqm_al_watani.LibyaAlRaqmAlWatani;
import io.publicprojects.libya_al_raqm_al_watani.ErrorKind;
import io.publicprojects.libya_al_raqm_al_watani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

LibyaAlRaqmAlWatani id = LibyaAlRaqmAlWatani.parse("119800012345");
assertEquals("119800012345", id.value());
assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.libya_al_raqm_al_watani.LibyaAlRaqmAlWatani;
import io.publicprojects.libya_al_raqm_al_watani.ErrorKind;
import io.publicprojects.libya_al_raqm_al_watani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("119800012345", LibyaAlRaqmAlWatani.compact("119800012345"));
```

### 5. Check many values at once

```java
import io.publicprojects.libya_al_raqm_al_watani.LibyaAlRaqmAlWatani;
import io.publicprojects.libya_al_raqm_al_watani.ErrorKind;
import io.publicprojects.libya_al_raqm_al_watani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("119800012345", "\u00a719800012345", "");
List<String> accepted = inputs.stream().filter(LibyaAlRaqmAlWatani::isValid).toList();
assertEquals(List.of("119800012345"), accepted);

long problems = inputs.stream().map(LibyaAlRaqmAlWatani::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.libya_al_raqm_al_watani.LibyaAlRaqmAlWatani;
import io.publicprojects.libya_al_raqm_al_watani.ErrorKind;
import io.publicprojects.libya_al_raqm_al_watani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> LibyaAlRaqmAlWatani.parse("\u00a719800012345"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(LibyaAlRaqmAlWatani.tryParse("\u00a719800012345").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `119800012345` | `Optional.empty()` |
| `11980001234` | `Optional.of(ErrorKind.LENGTH)` |
| `319800012345` | `Optional.of(ErrorKind.STRUCTURE)` |
| `118800012345` | `Optional.of(ErrorKind.STRUCTURE)` |
| `220050012345` | `Optional.empty()` |
| `§19800012345` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

## Validation rules

Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§19800012345` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `11980001234` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `319800012345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LibyaAlRaqmAlWatani.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `LibyaAlRaqmAlWatani.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `LibyaAlRaqmAlWatani.compact(String) : String` | The normalized form that is validated and stored. |
| `LibyaAlRaqmAlWatani` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `libya-al-raqm-al-watani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `libya-al-raqm-al-watani-input` and `libya-al-raqm-al-watani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
