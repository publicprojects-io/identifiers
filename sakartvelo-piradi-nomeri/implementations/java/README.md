# sakartvelo-piradi-nomeri-with-java

Validate the **Personal Number** of **Georgia** — პირადი ნომერი (Piradi nomeri) (საქართველო (Sakartvelo)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`sakartvelo-piradi-nomeri`](https://github.com/publicprojects-io/sakartvelo-piradi-nomeri/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

**Where to find it:** Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

| | |
|---|---|
| Country | Georgia (საქართველო (Sakartvelo)), ISO 3166 code `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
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
  <artifactId>sakartvelo-piradi-nomeri-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:sakartvelo-piradi-nomeri-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.sakartvelo_piradi_nomeri` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.sakartvelo_piradi_nomeri.SakartveloPiradiNomeri;

// A well-formed value passes.
SakartveloPiradiNomeri.validate("01001012345"); // Optional.empty
SakartveloPiradiNomeri.isValid("01001012345"); // true

// A malformed value fails with the rule it broke.
SakartveloPiradiNomeri.validate("\u00a71001012345"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.sakartvelo_piradi_nomeri.SakartveloPiradiNomeri;
import io.publicprojects.sakartvelo_piradi_nomeri.ErrorKind;
import io.publicprojects.sakartvelo_piradi_nomeri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "01001012345";
if (SakartveloPiradiNomeri.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(SakartveloPiradiNomeri.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.sakartvelo_piradi_nomeri.SakartveloPiradiNomeri;
import io.publicprojects.sakartvelo_piradi_nomeri.ErrorKind;
import io.publicprojects.sakartvelo_piradi_nomeri.IdentifierException;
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

Optional<ErrorKind> error = SakartveloPiradiNomeri.validate("\u00a71001012345");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.sakartvelo_piradi_nomeri.SakartveloPiradiNomeri;
import io.publicprojects.sakartvelo_piradi_nomeri.ErrorKind;
import io.publicprojects.sakartvelo_piradi_nomeri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

SakartveloPiradiNomeri id = SakartveloPiradiNomeri.parse("01001012345");
assertEquals("01001012345", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.sakartvelo_piradi_nomeri.SakartveloPiradiNomeri;
import io.publicprojects.sakartvelo_piradi_nomeri.ErrorKind;
import io.publicprojects.sakartvelo_piradi_nomeri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("01001012345", SakartveloPiradiNomeri.compact("01001012345"));
```

### 5. Check many values at once

```java
import io.publicprojects.sakartvelo_piradi_nomeri.SakartveloPiradiNomeri;
import io.publicprojects.sakartvelo_piradi_nomeri.ErrorKind;
import io.publicprojects.sakartvelo_piradi_nomeri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("01001012345", "\u00a71001012345", "");
List<String> accepted = inputs.stream().filter(SakartveloPiradiNomeri::isValid).toList();
assertEquals(List.of("01001012345"), accepted);

long problems = inputs.stream().map(SakartveloPiradiNomeri::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.sakartvelo_piradi_nomeri.SakartveloPiradiNomeri;
import io.publicprojects.sakartvelo_piradi_nomeri.ErrorKind;
import io.publicprojects.sakartvelo_piradi_nomeri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> SakartveloPiradiNomeri.parse("\u00a71001012345"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(SakartveloPiradiNomeri.tryParse("\u00a71001012345").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01001012345` | `Optional.empty()` |
| `0100101234` | `Optional.of(ErrorKind.LENGTH)` |
| `§1001012345` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

## Validation rules

Eleven digits, the personal number: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and the digits are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1001012345` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `0100101234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SakartveloPiradiNomeri.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `SakartveloPiradiNomeri.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `SakartveloPiradiNomeri.compact(String) : String` | The normalized form that is validated and stored. |
| `SakartveloPiradiNomeri` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `sakartvelo-piradi-nomeri` for every input.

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
- Lily Design System `sakartvelo-piradi-nomeri-input` and `sakartvelo-piradi-nomeri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
