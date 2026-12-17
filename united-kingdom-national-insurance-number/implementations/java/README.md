# united-kingdom-national-insurance-number-with-java

Validate the **National Insurance Number (NINO)** of **United Kingdom** in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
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
  <artifactId>united-kingdom-national-insurance-number-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:united-kingdom-national-insurance-number-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.united_kingdom_national_insurance_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber;

// A well-formed value passes.
UnitedKingdomNationalInsuranceNumber.validate("AB 12 34 56 C"); // Optional.empty
UnitedKingdomNationalInsuranceNumber.isValid("AB 12 34 56 C"); // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalInsuranceNumber.validate("\u00a7B 12 34 56 C"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber;
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind;
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "AB 12 34 56 C";
if (UnitedKingdomNationalInsuranceNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(UnitedKingdomNationalInsuranceNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber;
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind;
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException;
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

Optional<ErrorKind> error = UnitedKingdomNationalInsuranceNumber.validate("\u00a7B 12 34 56 C");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber;
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind;
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

UnitedKingdomNationalInsuranceNumber id = UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C");
assertEquals("AB123456C", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber;
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind;
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("AB123456C", UnitedKingdomNationalInsuranceNumber.compact("AB 12 34 56 C"));
```

### 5. Check many values at once

```java
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber;
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind;
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("AB 12 34 56 C", "\u00a7B 12 34 56 C", "");
List<String> accepted = inputs.stream().filter(UnitedKingdomNationalInsuranceNumber::isValid).toList();
assertEquals(List.of("AB 12 34 56 C"), accepted);

long problems = inputs.stream().map(UnitedKingdomNationalInsuranceNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber;
import io.publicprojects.united_kingdom_national_insurance_number.ErrorKind;
import io.publicprojects.united_kingdom_national_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> UnitedKingdomNationalInsuranceNumber.parse("\u00a7B 12 34 56 C"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(UnitedKingdomNationalInsuranceNumber.tryParse("\u00a7B 12 34 56 C").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `Optional.empty()` |
| `JG103759A` | `Optional.empty()` |
| `DA123456C` | `Optional.of(ErrorKind.STRUCTURE)` |
| `AO123456C` | `Optional.of(ErrorKind.STRUCTURE)` |
| `BG123456C` | `Optional.of(ErrorKind.STRUCTURE)` |
| `ZZ123456C` | `Optional.of(ErrorKind.STRUCTURE)` |
| `AB123456E` | `Optional.of(ErrorKind.STRUCTURE)` |
| `AB12345C` | `Optional.of(ErrorKind.LENGTH)` |
| `AB123456A` | `Optional.empty()` |
| `§B 12 34 56 C` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `AB12345C` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalInsuranceNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `UnitedKingdomNationalInsuranceNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalInsuranceNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalInsuranceNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-insurance-number` for every input.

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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
