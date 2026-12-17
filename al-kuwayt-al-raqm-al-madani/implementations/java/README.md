# al-kuwayt-al-raqm-al-madani-with-java

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`al-kuwayt-al-raqm-al-madani`](https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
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
  <artifactId>al-kuwayt-al-raqm-al-madani-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:al-kuwayt-al-raqm-al-madani-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.al_kuwayt_al_raqm_al_madani` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.al_kuwayt_al_raqm_al_madani.AlKuwaytAlRaqmAlMadani;

// A well-formed value passes.
AlKuwaytAlRaqmAlMadani.validate("290011501239"); // Optional.empty
AlKuwaytAlRaqmAlMadani.isValid("290011501239"); // true

// A malformed value fails with the rule it broke.
AlKuwaytAlRaqmAlMadani.validate("\u00a790011501239"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.al_kuwayt_al_raqm_al_madani.AlKuwaytAlRaqmAlMadani;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.ErrorKind;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "290011501239";
if (AlKuwaytAlRaqmAlMadani.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(AlKuwaytAlRaqmAlMadani.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.al_kuwayt_al_raqm_al_madani.AlKuwaytAlRaqmAlMadani;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.ErrorKind;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.IdentifierException;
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

Optional<ErrorKind> error = AlKuwaytAlRaqmAlMadani.validate("\u00a790011501239");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.al_kuwayt_al_raqm_al_madani.AlKuwaytAlRaqmAlMadani;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.ErrorKind;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

AlKuwaytAlRaqmAlMadani id = AlKuwaytAlRaqmAlMadani.parse("290011501239");
assertEquals("290011501239", id.value());
assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.al_kuwayt_al_raqm_al_madani.AlKuwaytAlRaqmAlMadani;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.ErrorKind;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("290011501239", AlKuwaytAlRaqmAlMadani.compact("290011501239"));
```

### 5. Check many values at once

```java
import io.publicprojects.al_kuwayt_al_raqm_al_madani.AlKuwaytAlRaqmAlMadani;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.ErrorKind;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("290011501239", "\u00a790011501239", "");
List<String> accepted = inputs.stream().filter(AlKuwaytAlRaqmAlMadani::isValid).toList();
assertEquals(List.of("290011501239"), accepted);

long problems = inputs.stream().map(AlKuwaytAlRaqmAlMadani::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.al_kuwayt_al_raqm_al_madani.AlKuwaytAlRaqmAlMadani;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.ErrorKind;
import io.publicprojects.al_kuwayt_al_raqm_al_madani.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> AlKuwaytAlRaqmAlMadani.parse("\u00a790011501239"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(AlKuwaytAlRaqmAlMadani.tryParse("\u00a790011501239").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `290011501239` | `Optional.empty()` |
| `29001150123` | `Optional.of(ErrorKind.LENGTH)` |
| `190011501239` | `Optional.of(ErrorKind.STRUCTURE)` |
| `290013501239` | `Optional.of(ErrorKind.DATE)` |
| `290011501238` | `Optional.of(ErrorKind.CHECKSUM)` |
| `290011501247` | `Optional.empty()` |
| `000000000027` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§90011501239` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Validation rules

Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§90011501239` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `29001150123` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `190011501239` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `290013501239` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `290011501238` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AlKuwaytAlRaqmAlMadani.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `AlKuwaytAlRaqmAlMadani.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `AlKuwaytAlRaqmAlMadani.compact(String) : String` | The normalized form that is validated and stored. |
| `AlKuwaytAlRaqmAlMadani` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `al-kuwayt-al-raqm-al-madani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
