# turkiye-tc-kimlik-numarasi-with-java

Validate the **Turkish Republic Identity Number** of **Turkey** — T.C. Kimlik Numarası (Türkiye) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`turkiye-tc-kimlik-numarasi`](https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

| | |
|---|---|
| Country | Turkey (Türkiye), ISO 3166 code `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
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
  <artifactId>turkiye-tc-kimlik-numarasi-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:turkiye-tc-kimlik-numarasi-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.turkiye_tc_kimlik_numarasi` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.turkiye_tc_kimlik_numarasi.TurkiyeTcKimlikNumarasi;

// A well-formed value passes.
TurkiyeTcKimlikNumarasi.validate("10000000146"); // Optional.empty
TurkiyeTcKimlikNumarasi.isValid("10000000146"); // true

// A malformed value fails with the rule it broke.
TurkiyeTcKimlikNumarasi.validate("\u00a70000000146"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.turkiye_tc_kimlik_numarasi.TurkiyeTcKimlikNumarasi;
import io.publicprojects.turkiye_tc_kimlik_numarasi.ErrorKind;
import io.publicprojects.turkiye_tc_kimlik_numarasi.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "10000000146";
if (TurkiyeTcKimlikNumarasi.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(TurkiyeTcKimlikNumarasi.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.turkiye_tc_kimlik_numarasi.TurkiyeTcKimlikNumarasi;
import io.publicprojects.turkiye_tc_kimlik_numarasi.ErrorKind;
import io.publicprojects.turkiye_tc_kimlik_numarasi.IdentifierException;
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

Optional<ErrorKind> error = TurkiyeTcKimlikNumarasi.validate("\u00a70000000146");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.turkiye_tc_kimlik_numarasi.TurkiyeTcKimlikNumarasi;
import io.publicprojects.turkiye_tc_kimlik_numarasi.ErrorKind;
import io.publicprojects.turkiye_tc_kimlik_numarasi.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

TurkiyeTcKimlikNumarasi id = TurkiyeTcKimlikNumarasi.parse("10000000146");
assertEquals("10000000146", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.turkiye_tc_kimlik_numarasi.TurkiyeTcKimlikNumarasi;
import io.publicprojects.turkiye_tc_kimlik_numarasi.ErrorKind;
import io.publicprojects.turkiye_tc_kimlik_numarasi.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("10000000146", TurkiyeTcKimlikNumarasi.compact("10000000146"));
```

### 5. Check many values at once

```java
import io.publicprojects.turkiye_tc_kimlik_numarasi.TurkiyeTcKimlikNumarasi;
import io.publicprojects.turkiye_tc_kimlik_numarasi.ErrorKind;
import io.publicprojects.turkiye_tc_kimlik_numarasi.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("10000000146", "\u00a70000000146", "");
List<String> accepted = inputs.stream().filter(TurkiyeTcKimlikNumarasi::isValid).toList();
assertEquals(List.of("10000000146"), accepted);

long problems = inputs.stream().map(TurkiyeTcKimlikNumarasi::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.turkiye_tc_kimlik_numarasi.TurkiyeTcKimlikNumarasi;
import io.publicprojects.turkiye_tc_kimlik_numarasi.ErrorKind;
import io.publicprojects.turkiye_tc_kimlik_numarasi.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> TurkiyeTcKimlikNumarasi.parse("\u00a70000000146"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(TurkiyeTcKimlikNumarasi.tryParse("\u00a70000000146").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10000000146` | `Optional.empty()` |
| `1234567890` | `Optional.of(ErrorKind.LENGTH)` |
| `1234567890x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `00000000146` | `Optional.of(ErrorKind.STRUCTURE)` |
| `20000000146` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§0000000146` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Validation rules

Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `1234567890x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1234567890` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00000000146` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `20000000146` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `TurkiyeTcKimlikNumarasi.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `TurkiyeTcKimlikNumarasi.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `TurkiyeTcKimlikNumarasi.compact(String) : String` | The normalized form that is validated and stored. |
| `TurkiyeTcKimlikNumarasi` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `turkiye-tc-kimlik-numarasi` for every input.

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

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
