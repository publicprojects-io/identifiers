# hong-kong-identity-card-with-java

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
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
  <artifactId>hong-kong-identity-card-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:hong-kong-identity-card-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.hong_kong_identity_card` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard;

// A well-formed value passes.
HongKongIdentityCard.validate("A123456(3)"); // Optional.empty
HongKongIdentityCard.isValid("A123456(3)"); // true

// A malformed value fails with the rule it broke.
HongKongIdentityCard.validate("\u00a7123456(3)"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard;
import io.publicprojects.hong_kong_identity_card.ErrorKind;
import io.publicprojects.hong_kong_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "A123456(3)";
if (HongKongIdentityCard.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(HongKongIdentityCard.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard;
import io.publicprojects.hong_kong_identity_card.ErrorKind;
import io.publicprojects.hong_kong_identity_card.IdentifierException;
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

Optional<ErrorKind> error = HongKongIdentityCard.validate("\u00a7123456(3)");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard;
import io.publicprojects.hong_kong_identity_card.ErrorKind;
import io.publicprojects.hong_kong_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

HongKongIdentityCard id = HongKongIdentityCard.parse("A123456(3)");
assertEquals("A1234563", id.value());
assertEquals("stored 8 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard;
import io.publicprojects.hong_kong_identity_card.ErrorKind;
import io.publicprojects.hong_kong_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("A1234563", HongKongIdentityCard.compact("A123456(3)"));
```

### 5. Check many values at once

```java
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard;
import io.publicprojects.hong_kong_identity_card.ErrorKind;
import io.publicprojects.hong_kong_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("A123456(3)", "\u00a7123456(3)", "");
List<String> accepted = inputs.stream().filter(HongKongIdentityCard::isValid).toList();
assertEquals(List.of("A123456(3)"), accepted);

long problems = inputs.stream().map(HongKongIdentityCard::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard;
import io.publicprojects.hong_kong_identity_card.ErrorKind;
import io.publicprojects.hong_kong_identity_card.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> HongKongIdentityCard.parse("\u00a7123456(3)"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(HongKongIdentityCard.tryParse("\u00a7123456(3)").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456(3)` | `Optional.empty()` |
| `A1234563` | `Optional.empty()` |
| `A123456(4)` | `Optional.of(ErrorKind.CHECKSUM)` |
| `123456AB(3)` | `Optional.of(ErrorKind.STRUCTURE)` |
| `A12345(3)` | `Optional.of(ErrorKind.LENGTH)` |
| `a123456(3)` | `Optional.of(ErrorKind.CHARACTERS)` |
| `AB123402(A)` | `Optional.empty()` |
| `A123404(0)` | `Optional.empty()` |
| `ABC12345(6)` | `Optional.of(ErrorKind.STRUCTURE)` |
| `A123456(B)` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§123456(3)` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Validation rules

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `a123456(3)` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `123456AB(3)` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `A12345(3)` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456(4)` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `HongKongIdentityCard.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `HongKongIdentityCard.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `HongKongIdentityCard.compact(String) : String` | The normalized form that is validated and stored. |
| `HongKongIdentityCard` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `hong-kong-identity-card` for every input.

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

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- [Specification](spec/index.md)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
