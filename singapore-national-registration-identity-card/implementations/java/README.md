# singapore-national-registration-identity-card-with-java

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`singapore-national-registration-identity-card`](https://github.com/publicprojects-io/singapore-national-registration-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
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
  <artifactId>singapore-national-registration-identity-card-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:singapore-national-registration-identity-card-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.singapore_national_registration_identity_card` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard;

// A well-formed value passes.
SingaporeNationalRegistrationIdentityCard.validate("S1234567D"); // Optional.empty
SingaporeNationalRegistrationIdentityCard.isValid("S1234567D"); // true

// A malformed value fails with the rule it broke.
SingaporeNationalRegistrationIdentityCard.validate("\u00a71234567D"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard;
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind;
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "S1234567D";
if (SingaporeNationalRegistrationIdentityCard.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(SingaporeNationalRegistrationIdentityCard.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard;
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind;
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException;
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

Optional<ErrorKind> error = SingaporeNationalRegistrationIdentityCard.validate("\u00a71234567D");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard;
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind;
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

SingaporeNationalRegistrationIdentityCard id = SingaporeNationalRegistrationIdentityCard.parse("S1234567D");
assertEquals("S1234567D", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard;
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind;
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("S1234567D", SingaporeNationalRegistrationIdentityCard.compact("S1234567D"));
```

### 5. Check many values at once

```java
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard;
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind;
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("S1234567D", "\u00a71234567D", "");
List<String> accepted = inputs.stream().filter(SingaporeNationalRegistrationIdentityCard::isValid).toList();
assertEquals(List.of("S1234567D"), accepted);

long problems = inputs.stream().map(SingaporeNationalRegistrationIdentityCard::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard;
import io.publicprojects.singapore_national_registration_identity_card.ErrorKind;
import io.publicprojects.singapore_national_registration_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> SingaporeNationalRegistrationIdentityCard.parse("\u00a71234567D"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(SingaporeNationalRegistrationIdentityCard.tryParse("\u00a71234567D").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `S1234567D` | `Optional.empty()` |
| `T1234567J` | `Optional.empty()` |
| `F1234567N` | `Optional.empty()` |
| `G1234567X` | `Optional.empty()` |
| `S1234567` | `Optional.of(ErrorKind.LENGTH)` |
| `01234567D` | `Optional.of(ErrorKind.STRUCTURE)` |
| `F1234567D` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§1234567D` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Validation rules

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567D` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `S1234567` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567D` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `F1234567D` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SingaporeNationalRegistrationIdentityCard.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `SingaporeNationalRegistrationIdentityCard.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `SingaporeNationalRegistrationIdentityCard.compact(String) : String` | The normalized form that is validated and stored. |
| `SingaporeNationalRegistrationIdentityCard` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `singapore-national-registration-identity-card` for every input.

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

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
