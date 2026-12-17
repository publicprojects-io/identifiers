# magyarorszag-taj-szam-with-java

Validate the **Social Security Identification Sign (TAJ)** of **Hungary** — Társadalombiztosítási Azonosító Jel (TAJ) (Magyarország) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`magyarorszag-taj-szam`](https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

**Where to find it:** Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

| | |
|---|---|
| Country | Hungary (Magyarország), ISO 3166 code `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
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
  <artifactId>magyarorszag-taj-szam-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:magyarorszag-taj-szam-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.magyarorszag_taj_szam` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam;

// A well-formed value passes.
MagyarorszagTajSzam.validate("111 111 110"); // Optional.empty
MagyarorszagTajSzam.isValid("111 111 110"); // true

// A malformed value fails with the rule it broke.
MagyarorszagTajSzam.validate("\u00a711 111 110"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam;
import io.publicprojects.magyarorszag_taj_szam.ErrorKind;
import io.publicprojects.magyarorszag_taj_szam.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "111 111 110";
if (MagyarorszagTajSzam.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(MagyarorszagTajSzam.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam;
import io.publicprojects.magyarorszag_taj_szam.ErrorKind;
import io.publicprojects.magyarorszag_taj_szam.IdentifierException;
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

Optional<ErrorKind> error = MagyarorszagTajSzam.validate("\u00a711 111 110");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam;
import io.publicprojects.magyarorszag_taj_szam.ErrorKind;
import io.publicprojects.magyarorszag_taj_szam.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

MagyarorszagTajSzam id = MagyarorszagTajSzam.parse("111 111 110");
assertEquals("111111110", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam;
import io.publicprojects.magyarorszag_taj_szam.ErrorKind;
import io.publicprojects.magyarorszag_taj_szam.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("111111110", MagyarorszagTajSzam.compact("111 111 110"));
```

### 5. Check many values at once

```java
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam;
import io.publicprojects.magyarorszag_taj_szam.ErrorKind;
import io.publicprojects.magyarorszag_taj_szam.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("111 111 110", "\u00a711 111 110", "");
List<String> accepted = inputs.stream().filter(MagyarorszagTajSzam::isValid).toList();
assertEquals(List.of("111 111 110"), accepted);

long problems = inputs.stream().map(MagyarorszagTajSzam::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam;
import io.publicprojects.magyarorszag_taj_szam.ErrorKind;
import io.publicprojects.magyarorszag_taj_szam.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> MagyarorszagTajSzam.parse("\u00a711 111 110"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(MagyarorszagTajSzam.tryParse("\u00a711 111 110").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111 111 110` | `Optional.empty()` |
| `123 456 788` | `Optional.empty()` |
| `123 456 789` | `Optional.of(ErrorKind.CHECKSUM)` |
| `123 456 78` | `Optional.of(ErrorKind.LENGTH)` |
| `123 456 78x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `111 111 111` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§11 111 110` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Validation rules

Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123 456 78` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `MagyarorszagTajSzam.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `MagyarorszagTajSzam.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `MagyarorszagTajSzam.compact(String) : String` | The normalized form that is validated and stored. |
| `MagyarorszagTajSzam` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `magyarorszag-taj-szam` for every input.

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

- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)
- [Specification](spec/index.md)
- Lily Design System `magyarorszag-taj-szam-input` and `magyarorszag-taj-szam-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
