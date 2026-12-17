# yisrael-teudat-zehut-with-java

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`yisrael-teudat-zehut`](https://github.com/publicprojects-io/yisrael-teudat-zehut/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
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
  <artifactId>yisrael-teudat-zehut-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:yisrael-teudat-zehut-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.yisrael_teudat_zehut` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut;

// A well-formed value passes.
YisraelTeudatZehut.validate("000000018"); // Optional.empty
YisraelTeudatZehut.isValid("000000018"); // true

// A malformed value fails with the rule it broke.
YisraelTeudatZehut.validate("\u00a700000018"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut;
import io.publicprojects.yisrael_teudat_zehut.ErrorKind;
import io.publicprojects.yisrael_teudat_zehut.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "000000018";
if (YisraelTeudatZehut.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(YisraelTeudatZehut.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut;
import io.publicprojects.yisrael_teudat_zehut.ErrorKind;
import io.publicprojects.yisrael_teudat_zehut.IdentifierException;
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

Optional<ErrorKind> error = YisraelTeudatZehut.validate("\u00a700000018");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut;
import io.publicprojects.yisrael_teudat_zehut.ErrorKind;
import io.publicprojects.yisrael_teudat_zehut.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

YisraelTeudatZehut id = YisraelTeudatZehut.parse("000000018");
assertEquals("000000018", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut;
import io.publicprojects.yisrael_teudat_zehut.ErrorKind;
import io.publicprojects.yisrael_teudat_zehut.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("000000018", YisraelTeudatZehut.compact("000000018"));
```

### 5. Check many values at once

```java
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut;
import io.publicprojects.yisrael_teudat_zehut.ErrorKind;
import io.publicprojects.yisrael_teudat_zehut.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("000000018", "\u00a700000018", "");
List<String> accepted = inputs.stream().filter(YisraelTeudatZehut::isValid).toList();
assertEquals(List.of("000000018"), accepted);

long problems = inputs.stream().map(YisraelTeudatZehut::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.yisrael_teudat_zehut.YisraelTeudatZehut;
import io.publicprojects.yisrael_teudat_zehut.ErrorKind;
import io.publicprojects.yisrael_teudat_zehut.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> YisraelTeudatZehut.parse("\u00a700000018"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(YisraelTeudatZehut.tryParse("\u00a700000018").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `000000018` | `Optional.empty()` |
| `123456782` | `Optional.empty()` |
| `123456783` | `Optional.of(ErrorKind.CHECKSUM)` |
| `18` | `Optional.of(ErrorKind.LENGTH)` |
| `12345678x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `000000019` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§00000018` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Validation rules

Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `18` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `YisraelTeudatZehut.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `YisraelTeudatZehut.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `YisraelTeudatZehut.compact(String) : String` | The normalized form that is validated and stored. |
| `YisraelTeudatZehut` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `yisrael-teudat-zehut` for every input.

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

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- [Specification](spec/index.md)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
