# slovenija-emso-with-java

Validate the **Unique Master Citizen Number (EMŠO)** of **Slovenia** — Enotna Matična Številka Občana (EMŠO) (Slovenija) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`slovenija-emso`](https://github.com/publicprojects-io/slovenija-emso/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

**Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

| | |
|---|---|
| Country | Slovenia (Slovenija), ISO 3166 code `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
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
  <artifactId>slovenija-emso-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:slovenija-emso-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.slovenija_emso` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.slovenija_emso.SlovenijaEmso;

// A well-formed value passes.
SlovenijaEmso.validate("0101006500006"); // Optional.empty
SlovenijaEmso.isValid("0101006500006"); // true

// A malformed value fails with the rule it broke.
SlovenijaEmso.validate("\u00a7101006500006"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.slovenija_emso.SlovenijaEmso;
import io.publicprojects.slovenija_emso.ErrorKind;
import io.publicprojects.slovenija_emso.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "0101006500006";
if (SlovenijaEmso.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(SlovenijaEmso.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.slovenija_emso.SlovenijaEmso;
import io.publicprojects.slovenija_emso.ErrorKind;
import io.publicprojects.slovenija_emso.IdentifierException;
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

Optional<ErrorKind> error = SlovenijaEmso.validate("\u00a7101006500006");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.slovenija_emso.SlovenijaEmso;
import io.publicprojects.slovenija_emso.ErrorKind;
import io.publicprojects.slovenija_emso.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

SlovenijaEmso id = SlovenijaEmso.parse("0101006500006");
assertEquals("0101006500006", id.value());
assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.slovenija_emso.SlovenijaEmso;
import io.publicprojects.slovenija_emso.ErrorKind;
import io.publicprojects.slovenija_emso.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("0101006500006", SlovenijaEmso.compact("0101006500006"));
```

### 5. Check many values at once

```java
import io.publicprojects.slovenija_emso.SlovenijaEmso;
import io.publicprojects.slovenija_emso.ErrorKind;
import io.publicprojects.slovenija_emso.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("0101006500006", "\u00a7101006500006", "");
List<String> accepted = inputs.stream().filter(SlovenijaEmso::isValid).toList();
assertEquals(List.of("0101006500006"), accepted);

long problems = inputs.stream().map(SlovenijaEmso::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.slovenija_emso.SlovenijaEmso;
import io.publicprojects.slovenija_emso.ErrorKind;
import io.publicprojects.slovenija_emso.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> SlovenijaEmso.parse("\u00a7101006500006"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(SlovenijaEmso.tryParse("\u00a7101006500006").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `0101006500006` | `Optional.empty()` |
| `0101006500007` | `Optional.of(ErrorKind.CHECKSUM)` |
| `3102006500006` | `Optional.of(ErrorKind.DATE)` |
| `010100650000` | `Optional.of(ErrorKind.LENGTH)` |
| `010100650000x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `2902000500004` | `Optional.empty()` |
| `0101006500030` | `Optional.empty()` |
| `0101006500090` | `Optional.of(ErrorKind.CHECKSUM)` |
| `2902900500004` | `Optional.of(ErrorKind.DATE)` |
| `§101006500006` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

## Validation rules

Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `010100650000x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `010100650000` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `3102006500006` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101006500007` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SlovenijaEmso.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `SlovenijaEmso.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `SlovenijaEmso.compact(String) : String` | The normalized form that is validated and stored. |
| `SlovenijaEmso` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `slovenija-emso` for every input.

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

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- [Specification](spec/index.md)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
