# iran-kod-e-melli-with-java

Validate the **National Code** of **Iran** — کد ملی (Kod-e Melli) (ایران (Īrān)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`iran-kod-e-melli`](https://github.com/publicprojects-io/iran-kod-e-melli/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

**Where to find it:** Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

| | |
|---|---|
| Country | Iran (ایران (Īrān)), ISO 3166 code `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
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
  <artifactId>iran-kod-e-melli-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:iran-kod-e-melli-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.iran_kod_e_melli` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.iran_kod_e_melli.IranKodEMelli;

// A well-formed value passes.
IranKodEMelli.validate("0499370899"); // Optional.empty
IranKodEMelli.isValid("0499370899"); // true

// A malformed value fails with the rule it broke.
IranKodEMelli.validate("\u00a7499370899"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.iran_kod_e_melli.IranKodEMelli;
import io.publicprojects.iran_kod_e_melli.ErrorKind;
import io.publicprojects.iran_kod_e_melli.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "0499370899";
if (IranKodEMelli.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(IranKodEMelli.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.iran_kod_e_melli.IranKodEMelli;
import io.publicprojects.iran_kod_e_melli.ErrorKind;
import io.publicprojects.iran_kod_e_melli.IdentifierException;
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

Optional<ErrorKind> error = IranKodEMelli.validate("\u00a7499370899");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.iran_kod_e_melli.IranKodEMelli;
import io.publicprojects.iran_kod_e_melli.ErrorKind;
import io.publicprojects.iran_kod_e_melli.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IranKodEMelli id = IranKodEMelli.parse("0499370899");
assertEquals("0499370899", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.iran_kod_e_melli.IranKodEMelli;
import io.publicprojects.iran_kod_e_melli.ErrorKind;
import io.publicprojects.iran_kod_e_melli.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("0499370899", IranKodEMelli.compact("0499370899"));
```

### 5. Check many values at once

```java
import io.publicprojects.iran_kod_e_melli.IranKodEMelli;
import io.publicprojects.iran_kod_e_melli.ErrorKind;
import io.publicprojects.iran_kod_e_melli.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("0499370899", "\u00a7499370899", "");
List<String> accepted = inputs.stream().filter(IranKodEMelli::isValid).toList();
assertEquals(List.of("0499370899"), accepted);

long problems = inputs.stream().map(IranKodEMelli::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.iran_kod_e_melli.IranKodEMelli;
import io.publicprojects.iran_kod_e_melli.ErrorKind;
import io.publicprojects.iran_kod_e_melli.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> IranKodEMelli.parse("\u00a7499370899"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(IranKodEMelli.tryParse("\u00a7499370899").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `0499370899` | `Optional.empty()` |
| `0499370898` | `Optional.of(ErrorKind.CHECKSUM)` |
| `1111111111` | `Optional.of(ErrorKind.STRUCTURE)` |
| `049937089` | `Optional.of(ErrorKind.LENGTH)` |
| `049937089x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `0499370090` | `Optional.empty()` |
| `0499370041` | `Optional.empty()` |
| `0499370890` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§499370899` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Validation rules

Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `049937089x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `049937089` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1111111111` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0499370898` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `IranKodEMelli.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `IranKodEMelli.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `IranKodEMelli.compact(String) : String` | The normalized form that is validated and stored. |
| `IranKodEMelli` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `iran-kod-e-melli` for every input.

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

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
