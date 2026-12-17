# france-numero-d-identification-au-repertoire-with-java

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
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
  <artifactId>france-numero-d-identification-au-repertoire-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:france-numero-d-identification-au-repertoire-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.france_numero_d_identification_au_repertoire` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire;

// A well-formed value passes.
FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38"); // Optional.empty
FranceNumeroDIdentificationAuRepertoire.isValid("2 55 08 14 168 025 38"); // true

// A malformed value fails with the rule it broke.
FranceNumeroDIdentificationAuRepertoire.validate("\u00a7 55 08 14 168 025 38"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire;
import io.publicprojects.france_numero_d_identification_au_repertoire.ErrorKind;
import io.publicprojects.france_numero_d_identification_au_repertoire.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "2 55 08 14 168 025 38";
if (FranceNumeroDIdentificationAuRepertoire.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(FranceNumeroDIdentificationAuRepertoire.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire;
import io.publicprojects.france_numero_d_identification_au_repertoire.ErrorKind;
import io.publicprojects.france_numero_d_identification_au_repertoire.IdentifierException;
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

Optional<ErrorKind> error = FranceNumeroDIdentificationAuRepertoire.validate("\u00a7 55 08 14 168 025 38");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire;
import io.publicprojects.france_numero_d_identification_au_repertoire.ErrorKind;
import io.publicprojects.france_numero_d_identification_au_repertoire.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

FranceNumeroDIdentificationAuRepertoire id = FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38");
assertEquals("255081416802538", id.value());
assertEquals("stored 15 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire;
import io.publicprojects.france_numero_d_identification_au_repertoire.ErrorKind;
import io.publicprojects.france_numero_d_identification_au_repertoire.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("255081416802538", FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38"));
```

### 5. Check many values at once

```java
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire;
import io.publicprojects.france_numero_d_identification_au_repertoire.ErrorKind;
import io.publicprojects.france_numero_d_identification_au_repertoire.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("2 55 08 14 168 025 38", "\u00a7 55 08 14 168 025 38", "");
List<String> accepted = inputs.stream().filter(FranceNumeroDIdentificationAuRepertoire::isValid).toList();
assertEquals(List.of("2 55 08 14 168 025 38"), accepted);

long problems = inputs.stream().map(FranceNumeroDIdentificationAuRepertoire::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire;
import io.publicprojects.france_numero_d_identification_au_repertoire.ErrorKind;
import io.publicprojects.france_numero_d_identification_au_repertoire.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> FranceNumeroDIdentificationAuRepertoire.parse("\u00a7 55 08 14 168 025 38"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(FranceNumeroDIdentificationAuRepertoire.tryParse("\u00a7 55 08 14 168 025 38").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `Optional.empty()` |
| `185072C12345600` | `Optional.of(ErrorKind.CHARACTERS)` |
| `1850775123456` | `Optional.of(ErrorKind.LENGTH)` |
| `1850775123456x1` | `Optional.of(ErrorKind.CHARACTERS)` |
| `A55081416802538` | `Optional.of(ErrorKind.STRUCTURE)` |
| `055081416802538` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§ 55 08 14 168 025 38` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1850775123456` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `FranceNumeroDIdentificationAuRepertoire.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `FranceNumeroDIdentificationAuRepertoire.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `FranceNumeroDIdentificationAuRepertoire.compact(String) : String` | The normalized form that is validated and stored. |
| `FranceNumeroDIdentificationAuRepertoire` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `france-numero-d-identification-au-repertoire` for every input.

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

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
