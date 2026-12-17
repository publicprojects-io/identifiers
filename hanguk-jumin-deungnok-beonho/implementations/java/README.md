# hanguk-jumin-deungnok-beonho-with-java

Validate the **Resident Registration Number (RRN)** of **South Korea** — 주민등록번호 (Jumin Deungnok Beonho) (한국 (Hanguk)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`hanguk-jumin-deungnok-beonho`](https://github.com/publicprojects-io/hanguk-jumin-deungnok-beonho/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

**Where to find it:** Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

| | |
|---|---|
| Country | South Korea (한국 (Hanguk)), ISO 3166 code `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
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
  <artifactId>hanguk-jumin-deungnok-beonho-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:hanguk-jumin-deungnok-beonho-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.hanguk_jumin_deungnok_beonho` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho;

// A well-formed value passes.
HangukJuminDeungnokBeonho.validate("800101-1234567"); // Optional.empty
HangukJuminDeungnokBeonho.isValid("800101-1234567"); // true

// A malformed value fails with the rule it broke.
HangukJuminDeungnokBeonho.validate("\u00a700101-1234567"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho;
import io.publicprojects.hanguk_jumin_deungnok_beonho.ErrorKind;
import io.publicprojects.hanguk_jumin_deungnok_beonho.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "800101-1234567";
if (HangukJuminDeungnokBeonho.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(HangukJuminDeungnokBeonho.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho;
import io.publicprojects.hanguk_jumin_deungnok_beonho.ErrorKind;
import io.publicprojects.hanguk_jumin_deungnok_beonho.IdentifierException;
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

Optional<ErrorKind> error = HangukJuminDeungnokBeonho.validate("\u00a700101-1234567");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho;
import io.publicprojects.hanguk_jumin_deungnok_beonho.ErrorKind;
import io.publicprojects.hanguk_jumin_deungnok_beonho.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

HangukJuminDeungnokBeonho id = HangukJuminDeungnokBeonho.parse("800101-1234567");
assertEquals("8001011234567", id.value());
assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho;
import io.publicprojects.hanguk_jumin_deungnok_beonho.ErrorKind;
import io.publicprojects.hanguk_jumin_deungnok_beonho.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("8001011234567", HangukJuminDeungnokBeonho.compact("800101-1234567"));
```

### 5. Check many values at once

```java
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho;
import io.publicprojects.hanguk_jumin_deungnok_beonho.ErrorKind;
import io.publicprojects.hanguk_jumin_deungnok_beonho.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("800101-1234567", "\u00a700101-1234567", "");
List<String> accepted = inputs.stream().filter(HangukJuminDeungnokBeonho::isValid).toList();
assertEquals(List.of("800101-1234567"), accepted);

long problems = inputs.stream().map(HangukJuminDeungnokBeonho::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho;
import io.publicprojects.hanguk_jumin_deungnok_beonho.ErrorKind;
import io.publicprojects.hanguk_jumin_deungnok_beonho.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> HangukJuminDeungnokBeonho.parse("\u00a700101-1234567"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(HangukJuminDeungnokBeonho.tryParse("\u00a700101-1234567").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `800101-1234567` | `Optional.empty()` |
| `000229-3000000` | `Optional.empty()` |
| `000229-1000000` | `Optional.of(ErrorKind.DATE)` |
| `800101123456` | `Optional.of(ErrorKind.LENGTH)` |
| `§00101-1234567` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check digit, so the old check is not applied: only the date.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§00101-1234567` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `800101123456` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `000229-1000000` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `HangukJuminDeungnokBeonho.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `HangukJuminDeungnokBeonho.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `HangukJuminDeungnokBeonho.compact(String) : String` | The normalized form that is validated and stored. |
| `HangukJuminDeungnokBeonho` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `hanguk-jumin-deungnok-beonho` for every input.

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

- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
- [Specification](spec/index.md)
- Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
