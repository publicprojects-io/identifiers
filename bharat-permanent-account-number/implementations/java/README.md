# bharat-permanent-account-number-with-java

Validate the **Permanent Account Number (PAN)** of **India** — Permanent Account Number (PAN) (भारत (Bhārat)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`bharat-permanent-account-number`](https://github.com/publicprojects-io/bharat-permanent-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

**Where to find it:** Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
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
  <artifactId>bharat-permanent-account-number-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:bharat-permanent-account-number-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.bharat_permanent_account_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber;

// A well-formed value passes.
BharatPermanentAccountNumber.validate("ABCPE1234F"); // Optional.empty
BharatPermanentAccountNumber.isValid("ABCPE1234F"); // true

// A malformed value fails with the rule it broke.
BharatPermanentAccountNumber.validate("\u00a7BCPE1234F"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber;
import io.publicprojects.bharat_permanent_account_number.ErrorKind;
import io.publicprojects.bharat_permanent_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "ABCPE1234F";
if (BharatPermanentAccountNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(BharatPermanentAccountNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber;
import io.publicprojects.bharat_permanent_account_number.ErrorKind;
import io.publicprojects.bharat_permanent_account_number.IdentifierException;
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

Optional<ErrorKind> error = BharatPermanentAccountNumber.validate("\u00a7BCPE1234F");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber;
import io.publicprojects.bharat_permanent_account_number.ErrorKind;
import io.publicprojects.bharat_permanent_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

BharatPermanentAccountNumber id = BharatPermanentAccountNumber.parse("ABCPE1234F");
assertEquals("ABCPE1234F", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber;
import io.publicprojects.bharat_permanent_account_number.ErrorKind;
import io.publicprojects.bharat_permanent_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("ABCPE1234F", BharatPermanentAccountNumber.compact("ABCPE1234F"));
```

### 5. Check many values at once

```java
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber;
import io.publicprojects.bharat_permanent_account_number.ErrorKind;
import io.publicprojects.bharat_permanent_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("ABCPE1234F", "\u00a7BCPE1234F", "");
List<String> accepted = inputs.stream().filter(BharatPermanentAccountNumber::isValid).toList();
assertEquals(List.of("ABCPE1234F"), accepted);

long problems = inputs.stream().map(BharatPermanentAccountNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber;
import io.publicprojects.bharat_permanent_account_number.ErrorKind;
import io.publicprojects.bharat_permanent_account_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> BharatPermanentAccountNumber.parse("\u00a7BCPE1234F"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(BharatPermanentAccountNumber.tryParse("\u00a7BCPE1234F").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ABCPE1234F` | `Optional.empty()` |
| `ABCPE1234` | `Optional.of(ErrorKind.LENGTH)` |
| `ABCPE12345` | `Optional.of(ErrorKind.STRUCTURE)` |
| `ABCXE1234F` | `Optional.of(ErrorKind.STRUCTURE)` |
| `ABCPE0000F` | `Optional.of(ErrorKind.STRUCTURE)` |
| `ABCCE1234F` | `Optional.empty()` |
| `§BCPE1234F` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Validation rules

Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BCPE1234F` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `ABCPE1234` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `ABCPE12345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BharatPermanentAccountNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `BharatPermanentAccountNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `BharatPermanentAccountNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `BharatPermanentAccountNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `bharat-permanent-account-number` for every input.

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

- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
- [Specification](spec/index.md)
- Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
