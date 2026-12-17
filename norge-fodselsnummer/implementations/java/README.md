# norge-fodselsnummer-with-java

Validate the **Birth Number / 11-digit Personal ID** of **Norway** — Fødselsnummer (Norge) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`norge-fodselsnummer`](https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

**Where to find it:** Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

| | |
|---|---|
| Country | Norway (Norge), ISO 3166 code `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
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
  <artifactId>norge-fodselsnummer-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:norge-fodselsnummer-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.norge_fodselsnummer` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer;

// A well-formed value passes.
NorgeFodselsnummer.validate("01010750160"); // Optional.empty
NorgeFodselsnummer.isValid("01010750160"); // true

// A malformed value fails with the rule it broke.
NorgeFodselsnummer.validate("\u00a71010750160"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer;
import io.publicprojects.norge_fodselsnummer.ErrorKind;
import io.publicprojects.norge_fodselsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "01010750160";
if (NorgeFodselsnummer.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(NorgeFodselsnummer.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer;
import io.publicprojects.norge_fodselsnummer.ErrorKind;
import io.publicprojects.norge_fodselsnummer.IdentifierException;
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

Optional<ErrorKind> error = NorgeFodselsnummer.validate("\u00a71010750160");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer;
import io.publicprojects.norge_fodselsnummer.ErrorKind;
import io.publicprojects.norge_fodselsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

NorgeFodselsnummer id = NorgeFodselsnummer.parse("01010750160");
assertEquals("01010750160", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer;
import io.publicprojects.norge_fodselsnummer.ErrorKind;
import io.publicprojects.norge_fodselsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("01010750160", NorgeFodselsnummer.compact("01010750160"));
```

### 5. Check many values at once

```java
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer;
import io.publicprojects.norge_fodselsnummer.ErrorKind;
import io.publicprojects.norge_fodselsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("01010750160", "\u00a71010750160", "");
List<String> accepted = inputs.stream().filter(NorgeFodselsnummer::isValid).toList();
assertEquals(List.of("01010750160"), accepted);

long problems = inputs.stream().map(NorgeFodselsnummer::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.norge_fodselsnummer.NorgeFodselsnummer;
import io.publicprojects.norge_fodselsnummer.ErrorKind;
import io.publicprojects.norge_fodselsnummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> NorgeFodselsnummer.parse("\u00a71010750160"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(NorgeFodselsnummer.tryParse("\u00a71010750160").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01010750160` | `Optional.empty()` |
| `0101851000` | `Optional.of(ErrorKind.LENGTH)` |
| `0101851000x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `81010750160` | `Optional.of(ErrorKind.DATE)` |
| `11010750160` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§1010750160` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Validation rules

Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `0101851000x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `0101851000` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `81010750160` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `11010750160` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NorgeFodselsnummer.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `NorgeFodselsnummer.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `NorgeFodselsnummer.compact(String) : String` | The normalized form that is validated and stored. |
| `NorgeFodselsnummer` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `norge-fodselsnummer` for every input.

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

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- [Specification](spec/index.md)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
