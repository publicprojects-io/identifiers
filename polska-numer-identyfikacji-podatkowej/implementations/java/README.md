# polska-numer-identyfikacji-podatkowej-with-java

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`polska-numer-identyfikacji-podatkowej`](https://github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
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
  <artifactId>polska-numer-identyfikacji-podatkowej-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:polska-numer-identyfikacji-podatkowej-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.polska_numer_identyfikacji_podatkowej` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.polska_numer_identyfikacji_podatkowej.PolskaNumerIdentyfikacjiPodatkowej;

// A well-formed value passes.
PolskaNumerIdentyfikacjiPodatkowej.validate("123-456-32-18"); // Optional.empty
PolskaNumerIdentyfikacjiPodatkowej.isValid("123-456-32-18"); // true

// A malformed value fails with the rule it broke.
PolskaNumerIdentyfikacjiPodatkowej.validate("\u00a723-456-32-18"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.polska_numer_identyfikacji_podatkowej.PolskaNumerIdentyfikacjiPodatkowej;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.ErrorKind;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "123-456-32-18";
if (PolskaNumerIdentyfikacjiPodatkowej.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(PolskaNumerIdentyfikacjiPodatkowej.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.polska_numer_identyfikacji_podatkowej.PolskaNumerIdentyfikacjiPodatkowej;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.ErrorKind;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.IdentifierException;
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

Optional<ErrorKind> error = PolskaNumerIdentyfikacjiPodatkowej.validate("\u00a723-456-32-18");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.polska_numer_identyfikacji_podatkowej.PolskaNumerIdentyfikacjiPodatkowej;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.ErrorKind;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

PolskaNumerIdentyfikacjiPodatkowej id = PolskaNumerIdentyfikacjiPodatkowej.parse("123-456-32-18");
assertEquals("1234563218", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.polska_numer_identyfikacji_podatkowej.PolskaNumerIdentyfikacjiPodatkowej;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.ErrorKind;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("1234563218", PolskaNumerIdentyfikacjiPodatkowej.compact("123-456-32-18"));
```

### 5. Check many values at once

```java
import io.publicprojects.polska_numer_identyfikacji_podatkowej.PolskaNumerIdentyfikacjiPodatkowej;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.ErrorKind;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("123-456-32-18", "\u00a723-456-32-18", "");
List<String> accepted = inputs.stream().filter(PolskaNumerIdentyfikacjiPodatkowej::isValid).toList();
assertEquals(List.of("123-456-32-18"), accepted);

long problems = inputs.stream().map(PolskaNumerIdentyfikacjiPodatkowej::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.polska_numer_identyfikacji_podatkowej.PolskaNumerIdentyfikacjiPodatkowej;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.ErrorKind;
import io.publicprojects.polska_numer_identyfikacji_podatkowej.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> PolskaNumerIdentyfikacjiPodatkowej.parse("\u00a723-456-32-18"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(PolskaNumerIdentyfikacjiPodatkowej.tryParse("\u00a723-456-32-18").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-456-32-18` | `Optional.empty()` |
| `526-025-02-74` | `Optional.empty()` |
| `526-025-02` | `Optional.of(ErrorKind.LENGTH)` |
| `0234563218` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§23-456-32-18` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

10 numeric digits used for tax identification.

## Validation rules

Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§23-456-32-18` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `526-025-02` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0234563218` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PolskaNumerIdentyfikacjiPodatkowej.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `PolskaNumerIdentyfikacjiPodatkowej.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `PolskaNumerIdentyfikacjiPodatkowej.compact(String) : String` | The normalized form that is validated and stored. |
| `PolskaNumerIdentyfikacjiPodatkowej` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `polska-numer-identyfikacji-podatkowej` for every input.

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

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- [Specification](spec/index.md)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
