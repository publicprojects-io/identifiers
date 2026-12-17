# liechtenstein-national-identity-card-number-with-java

Validate the **National Identity Card Number** of **Liechtenstein** — Identitätskarten-Nummer (Liechtenstein) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`liechtenstein-national-identity-card-number`](https://github.com/publicprojects-io/liechtenstein-national-identity-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

**Where to find it:** Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

| | |
|---|---|
| Country | Liechtenstein, ISO 3166 code `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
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
  <artifactId>liechtenstein-national-identity-card-number-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:liechtenstein-national-identity-card-number-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.liechtenstein_national_identity_card_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber;

// A well-formed value passes.
LiechtensteinNationalIdentityCardNumber.validate("ID022143586"); // Optional.empty
LiechtensteinNationalIdentityCardNumber.isValid("ID022143586"); // true

// A malformed value fails with the rule it broke.
LiechtensteinNationalIdentityCardNumber.validate("\u00a7D022143586"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber;
import io.publicprojects.liechtenstein_national_identity_card_number.ErrorKind;
import io.publicprojects.liechtenstein_national_identity_card_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "ID022143586";
if (LiechtensteinNationalIdentityCardNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(LiechtensteinNationalIdentityCardNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber;
import io.publicprojects.liechtenstein_national_identity_card_number.ErrorKind;
import io.publicprojects.liechtenstein_national_identity_card_number.IdentifierException;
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

Optional<ErrorKind> error = LiechtensteinNationalIdentityCardNumber.validate("\u00a7D022143586");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber;
import io.publicprojects.liechtenstein_national_identity_card_number.ErrorKind;
import io.publicprojects.liechtenstein_national_identity_card_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

LiechtensteinNationalIdentityCardNumber id = LiechtensteinNationalIdentityCardNumber.parse("ID022143586");
assertEquals("ID022143586", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber;
import io.publicprojects.liechtenstein_national_identity_card_number.ErrorKind;
import io.publicprojects.liechtenstein_national_identity_card_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("ID022143586", LiechtensteinNationalIdentityCardNumber.compact("ID022143586"));
```

### 5. Check many values at once

```java
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber;
import io.publicprojects.liechtenstein_national_identity_card_number.ErrorKind;
import io.publicprojects.liechtenstein_national_identity_card_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("ID022143586", "\u00a7D022143586", "");
List<String> accepted = inputs.stream().filter(LiechtensteinNationalIdentityCardNumber::isValid).toList();
assertEquals(List.of("ID022143586"), accepted);

long problems = inputs.stream().map(LiechtensteinNationalIdentityCardNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber;
import io.publicprojects.liechtenstein_national_identity_card_number.ErrorKind;
import io.publicprojects.liechtenstein_national_identity_card_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> LiechtensteinNationalIdentityCardNumber.parse("\u00a7D022143586"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(LiechtensteinNationalIdentityCardNumber.tryParse("\u00a7D022143586").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ID022143586` | `Optional.empty()` |
| `ID0221435860` | `Optional.of(ErrorKind.LENGTH)` |
| `0D022143586` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§D022143586` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

## Validation rules

Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§D022143586` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `ID0221435860` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0D022143586` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LiechtensteinNationalIdentityCardNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `LiechtensteinNationalIdentityCardNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `LiechtensteinNationalIdentityCardNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `LiechtensteinNationalIdentityCardNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `liechtenstein-national-identity-card-number` for every input.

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

- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)
- [Specification](spec/index.md)
- Lily Design System `liechtenstein-national-identity-card-number-input` and `liechtenstein-national-identity-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
