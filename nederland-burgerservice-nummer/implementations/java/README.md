# nederland-burgerservice-nummer-with-java

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`nederland-burgerservice-nummer`](https://github.com/publicprojects-io/nederland-burgerservice-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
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
  <artifactId>nederland-burgerservice-nummer-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:nederland-burgerservice-nummer-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.nederland_burgerservice_nummer` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer;

// A well-formed value passes.
NederlandBurgerserviceNummer.validate("111222333"); // Optional.empty
NederlandBurgerserviceNummer.isValid("111222333"); // true

// A malformed value fails with the rule it broke.
NederlandBurgerserviceNummer.validate("\u00a711222333"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer;
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind;
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "111222333";
if (NederlandBurgerserviceNummer.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(NederlandBurgerserviceNummer.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer;
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind;
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException;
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

Optional<ErrorKind> error = NederlandBurgerserviceNummer.validate("\u00a711222333");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer;
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind;
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

NederlandBurgerserviceNummer id = NederlandBurgerserviceNummer.parse("111222333");
assertEquals("111222333", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer;
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind;
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("111222333", NederlandBurgerserviceNummer.compact("111222333"));
```

### 5. Check many values at once

```java
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer;
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind;
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("111222333", "\u00a711222333", "");
List<String> accepted = inputs.stream().filter(NederlandBurgerserviceNummer::isValid).toList();
assertEquals(List.of("111222333"), accepted);

long problems = inputs.stream().map(NederlandBurgerserviceNummer::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.nederland_burgerservice_nummer.NederlandBurgerserviceNummer;
import io.publicprojects.nederland_burgerservice_nummer.ErrorKind;
import io.publicprojects.nederland_burgerservice_nummer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> NederlandBurgerserviceNummer.parse("\u00a711222333"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(NederlandBurgerserviceNummer.tryParse("\u00a711222333").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111222333` | `Optional.empty()` |
| `111222334` | `Optional.of(ErrorKind.CHECKSUM)` |
| `000000000` | `Optional.of(ErrorKind.CHECKSUM)` |
| `11122233` | `Optional.of(ErrorKind.LENGTH)` |
| `11122233a` | `Optional.of(ErrorKind.CHARACTERS)` |
| `§11222333` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Validation rules

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11122233a` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `11122233` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `111222334` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NederlandBurgerserviceNummer.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `NederlandBurgerserviceNummer.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `NederlandBurgerserviceNummer.compact(String) : String` | The normalized form that is validated and stored. |
| `NederlandBurgerserviceNummer` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `nederland-burgerservice-nummer` for every input.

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

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- [Specification](spec/index.md)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
