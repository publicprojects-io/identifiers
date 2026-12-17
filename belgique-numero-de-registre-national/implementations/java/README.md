# belgique-numero-de-registre-national-with-java

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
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
  <artifactId>belgique-numero-de-registre-national-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:belgique-numero-de-registre-national-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.belgique_numero_de_registre_national` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational;

// A well-formed value passes.
BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28"); // Optional.empty
BelgiqueNumeroDeRegistreNational.isValid("85.07.30-033.28"); // true

// A malformed value fails with the rule it broke.
BelgiqueNumeroDeRegistreNational.validate("\u00a75.07.30-033.28"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational;
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind;
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "85.07.30-033.28";
if (BelgiqueNumeroDeRegistreNational.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(BelgiqueNumeroDeRegistreNational.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational;
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind;
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException;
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

Optional<ErrorKind> error = BelgiqueNumeroDeRegistreNational.validate("\u00a75.07.30-033.28");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational;
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind;
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

BelgiqueNumeroDeRegistreNational id = BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28");
assertEquals("85073003328", id.value());
assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational;
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind;
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("85073003328", BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28"));
```

### 5. Check many values at once

```java
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational;
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind;
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("85.07.30-033.28", "\u00a75.07.30-033.28", "");
List<String> accepted = inputs.stream().filter(BelgiqueNumeroDeRegistreNational::isValid).toList();
assertEquals(List.of("85.07.30-033.28"), accepted);

long problems = inputs.stream().map(BelgiqueNumeroDeRegistreNational::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational;
import io.publicprojects.belgique_numero_de_registre_national.ErrorKind;
import io.publicprojects.belgique_numero_de_registre_national.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> BelgiqueNumeroDeRegistreNational.parse("\u00a75.07.30-033.28"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(BelgiqueNumeroDeRegistreNational.tryParse("\u00a75.07.30-033.28").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `Optional.empty()` |
| `85.07.30-033.29` | `Optional.of(ErrorKind.CHECKSUM)` |
| `85.19.30-033.28` | `Optional.of(ErrorKind.DATE)` |
| `85.07.32-033.28` | `Optional.of(ErrorKind.DATE)` |
| `85.07.30-000.28` | `Optional.of(ErrorKind.STRUCTURE)` |
| `85.07.30-033.2` | `Optional.of(ErrorKind.LENGTH)` |
| `85.07.30-033.2x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `20.01.01-001.37` | `Optional.empty()` |
| `00.01.01-001.05` | `Optional.empty()` |
| `85.27.30-033.71` | `Optional.empty()` |
| `85.47.30-033.17` | `Optional.empty()` |
| `85.00.00-001.38` | `Optional.empty()` |
| `85.13.01-001.00` | `Optional.of(ErrorKind.DATE)` |
| `85.07.30-000.61` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§5.07.30-033.28` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BelgiqueNumeroDeRegistreNational.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `BelgiqueNumeroDeRegistreNational.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `BelgiqueNumeroDeRegistreNational.compact(String) : String` | The normalized form that is validated and stored. |
| `BelgiqueNumeroDeRegistreNational` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
