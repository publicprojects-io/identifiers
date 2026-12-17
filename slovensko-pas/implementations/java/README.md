# slovensko-pas-with-java

Validate the **National Passport Number** of **Slovakia** — Cestovný pas (Slovensko) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`slovensko-pas`](https://github.com/publicprojects-io/slovensko-pas/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

**Where to find it:** Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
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
  <artifactId>slovensko-pas-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:slovensko-pas-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.slovensko_pas` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.slovensko_pas.SlovenskoPas;

// A well-formed value passes.
SlovenskoPas.validate("AB1234567"); // Optional.empty
SlovenskoPas.isValid("AB1234567"); // true

// A malformed value fails with the rule it broke.
SlovenskoPas.validate("\u00a7B1234567"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.slovensko_pas.SlovenskoPas;
import io.publicprojects.slovensko_pas.ErrorKind;
import io.publicprojects.slovensko_pas.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "AB1234567";
if (SlovenskoPas.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(SlovenskoPas.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.slovensko_pas.SlovenskoPas;
import io.publicprojects.slovensko_pas.ErrorKind;
import io.publicprojects.slovensko_pas.IdentifierException;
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

Optional<ErrorKind> error = SlovenskoPas.validate("\u00a7B1234567");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.slovensko_pas.SlovenskoPas;
import io.publicprojects.slovensko_pas.ErrorKind;
import io.publicprojects.slovensko_pas.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

SlovenskoPas id = SlovenskoPas.parse("AB1234567");
assertEquals("AB1234567", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.slovensko_pas.SlovenskoPas;
import io.publicprojects.slovensko_pas.ErrorKind;
import io.publicprojects.slovensko_pas.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("AB1234567", SlovenskoPas.compact("AB1234567"));
```

### 5. Check many values at once

```java
import io.publicprojects.slovensko_pas.SlovenskoPas;
import io.publicprojects.slovensko_pas.ErrorKind;
import io.publicprojects.slovensko_pas.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("AB1234567", "\u00a7B1234567", "");
List<String> accepted = inputs.stream().filter(SlovenskoPas::isValid).toList();
assertEquals(List.of("AB1234567"), accepted);

long problems = inputs.stream().map(SlovenskoPas::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.slovensko_pas.SlovenskoPas;
import io.publicprojects.slovensko_pas.ErrorKind;
import io.publicprojects.slovensko_pas.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> SlovenskoPas.parse("\u00a7B1234567"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(SlovenskoPas.tryParse("\u00a7B1234567").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB1234567` | `Optional.empty()` |
| `AB123456` | `Optional.of(ErrorKind.LENGTH)` |
| `0B1234567` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§B1234567` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

## Validation rules

Two upper-case letters followed by seven digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B1234567` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `AB123456` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0B1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SlovenskoPas.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `SlovenskoPas.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `SlovenskoPas.compact(String) : String` | The normalized form that is validated and stored. |
| `SlovenskoPas` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `slovensko-pas` for every input.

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

- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)
- [Specification](spec/index.md)
- Lily Design System `slovensko-pas-input` and `slovensko-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
