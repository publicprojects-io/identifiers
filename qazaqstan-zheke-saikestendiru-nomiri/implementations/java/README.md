# qazaqstan-zheke-saikestendiru-nomiri-with-java

Validate the **Individual Identification Number (IIN)** of **Kazakhstan** — Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) (Қазақстан (Qazaqstan)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`qazaqstan-zheke-saikestendiru-nomiri`](https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

**Where to find it:** Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)), ISO 3166 code `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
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
  <artifactId>qazaqstan-zheke-saikestendiru-nomiri-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:qazaqstan-zheke-saikestendiru-nomiri-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.QazaqstanZhekeSaikestendiruNomiri;

// A well-formed value passes.
QazaqstanZhekeSaikestendiruNomiri.validate("950101300016"); // Optional.empty
QazaqstanZhekeSaikestendiruNomiri.isValid("950101300016"); // true

// A malformed value fails with the rule it broke.
QazaqstanZhekeSaikestendiruNomiri.validate("\u00a750101300016"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.QazaqstanZhekeSaikestendiruNomiri;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.ErrorKind;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "950101300016";
if (QazaqstanZhekeSaikestendiruNomiri.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(QazaqstanZhekeSaikestendiruNomiri.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.QazaqstanZhekeSaikestendiruNomiri;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.ErrorKind;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.IdentifierException;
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

Optional<ErrorKind> error = QazaqstanZhekeSaikestendiruNomiri.validate("\u00a750101300016");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.QazaqstanZhekeSaikestendiruNomiri;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.ErrorKind;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

QazaqstanZhekeSaikestendiruNomiri id = QazaqstanZhekeSaikestendiruNomiri.parse("950101300016");
assertEquals("950101300016", id.value());
assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.QazaqstanZhekeSaikestendiruNomiri;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.ErrorKind;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("950101300016", QazaqstanZhekeSaikestendiruNomiri.compact("950101300016"));
```

### 5. Check many values at once

```java
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.QazaqstanZhekeSaikestendiruNomiri;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.ErrorKind;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("950101300016", "\u00a750101300016", "");
List<String> accepted = inputs.stream().filter(QazaqstanZhekeSaikestendiruNomiri::isValid).toList();
assertEquals(List.of("950101300016"), accepted);

long problems = inputs.stream().map(QazaqstanZhekeSaikestendiruNomiri::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.QazaqstanZhekeSaikestendiruNomiri;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.ErrorKind;
import io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> QazaqstanZhekeSaikestendiruNomiri.parse("\u00a750101300016"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(QazaqstanZhekeSaikestendiruNomiri.tryParse("\u00a750101300016").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `950101300016` | `Optional.empty()` |
| `850101701234` | `Optional.of(ErrorKind.STRUCTURE)` |
| `851301501234` | `Optional.of(ErrorKind.DATE)` |
| `8501015012` | `Optional.of(ErrorKind.LENGTH)` |
| `050101300016` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§50101300016` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Validation rules

Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§50101300016` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `8501015012` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `850101701234` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `851301501234` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `050101300016` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `QazaqstanZhekeSaikestendiruNomiri.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `QazaqstanZhekeSaikestendiruNomiri.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `QazaqstanZhekeSaikestendiruNomiri.compact(String) : String` | The normalized form that is validated and stored. |
| `QazaqstanZhekeSaikestendiruNomiri` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `qazaqstan-zheke-saikestendiru-nomiri` for every input.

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

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- [Specification](spec/index.md)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
