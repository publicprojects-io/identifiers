# italia-codice-fiscale-with-java

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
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
  <artifactId>italia-codice-fiscale-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:italia-codice-fiscale-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.italia_codice_fiscale` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale;

// A well-formed value passes.
ItaliaCodiceFiscale.validate("RSSMRA85T10A562S"); // Optional.empty
ItaliaCodiceFiscale.isValid("RSSMRA85T10A562S"); // true

// A malformed value fails with the rule it broke.
ItaliaCodiceFiscale.validate("\u00a7SSMRA85T10A562S"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale;
import io.publicprojects.italia_codice_fiscale.ErrorKind;
import io.publicprojects.italia_codice_fiscale.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "RSSMRA85T10A562S";
if (ItaliaCodiceFiscale.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(ItaliaCodiceFiscale.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale;
import io.publicprojects.italia_codice_fiscale.ErrorKind;
import io.publicprojects.italia_codice_fiscale.IdentifierException;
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

Optional<ErrorKind> error = ItaliaCodiceFiscale.validate("\u00a7SSMRA85T10A562S");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale;
import io.publicprojects.italia_codice_fiscale.ErrorKind;
import io.publicprojects.italia_codice_fiscale.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

ItaliaCodiceFiscale id = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S");
assertEquals("RSSMRA85T10A562S", id.value());
assertEquals("stored 16 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale;
import io.publicprojects.italia_codice_fiscale.ErrorKind;
import io.publicprojects.italia_codice_fiscale.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("RSSMRA85T10A562S", ItaliaCodiceFiscale.compact("RSSMRA85T10A562S"));
```

### 5. Check many values at once

```java
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale;
import io.publicprojects.italia_codice_fiscale.ErrorKind;
import io.publicprojects.italia_codice_fiscale.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("RSSMRA85T10A562S", "\u00a7SSMRA85T10A562S", "");
List<String> accepted = inputs.stream().filter(ItaliaCodiceFiscale::isValid).toList();
assertEquals(List.of("RSSMRA85T10A562S"), accepted);

long problems = inputs.stream().map(ItaliaCodiceFiscale::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale;
import io.publicprojects.italia_codice_fiscale.ErrorKind;
import io.publicprojects.italia_codice_fiscale.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> ItaliaCodiceFiscale.parse("\u00a7SSMRA85T10A562S"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(ItaliaCodiceFiscale.tryParse("\u00a7SSMRA85T10A562S").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `Optional.empty()` |
| `RSSMRA85T10A562T` | `Optional.of(ErrorKind.CHECKSUM)` |
| `RSSMRA85F10A562S` | `Optional.of(ErrorKind.DATE)` |
| `RSSMRA85T32A562S` | `Optional.of(ErrorKind.DATE)` |
| `1SSMRA85T10A562S` | `Optional.of(ErrorKind.STRUCTURE)` |
| `RSSMRA85T10A562` | `Optional.of(ErrorKind.LENGTH)` |
| `rssmra85t10a562s` | `Optional.of(ErrorKind.CHARACTERS)` |
| `RSSMRA62B25E205I` | `Optional.empty()` |
| `RSSMRA62B25E205Y` | `Optional.of(ErrorKind.CHECKSUM)` |
| `RSSMRA85T50A562W` | `Optional.empty()` |
| `RSSMRA85T10A56NH` | `Optional.empty()` |
| `RSSMRA85G10A562S` | `Optional.of(ErrorKind.DATE)` |
| `RSSMRA85B70A562S` | `Optional.of(ErrorKind.DATE)` |
| `RSSMRA85T101562S` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§SSMRA85T10A562S` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ItaliaCodiceFiscale.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `ItaliaCodiceFiscale.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `ItaliaCodiceFiscale.compact(String) : String` | The normalized form that is validated and stored. |
| `ItaliaCodiceFiscale` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
