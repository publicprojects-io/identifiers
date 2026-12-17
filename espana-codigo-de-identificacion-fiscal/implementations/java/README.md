# espana-codigo-de-identificacion-fiscal-with-java

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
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
  <artifactId>espana-codigo-de-identificacion-fiscal-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:espana-codigo-de-identificacion-fiscal-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.espana_codigo_de_identificacion_fiscal` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal;

// A well-formed value passes.
EspanaCodigoDeIdentificacionFiscal.validate("12345678Z"); // Optional.empty
EspanaCodigoDeIdentificacionFiscal.isValid("12345678Z"); // true

// A malformed value fails with the rule it broke.
EspanaCodigoDeIdentificacionFiscal.validate("\u00a72345678Z"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "12345678Z";
if (EspanaCodigoDeIdentificacionFiscal.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(EspanaCodigoDeIdentificacionFiscal.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException;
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

Optional<ErrorKind> error = EspanaCodigoDeIdentificacionFiscal.validate("\u00a72345678Z");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

EspanaCodigoDeIdentificacionFiscal id = EspanaCodigoDeIdentificacionFiscal.parse("12345678Z");
assertEquals("12345678Z", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("12345678Z", EspanaCodigoDeIdentificacionFiscal.compact("12345678Z"));
```

### 5. Check many values at once

```java
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("12345678Z", "\u00a72345678Z", "");
List<String> accepted = inputs.stream().filter(EspanaCodigoDeIdentificacionFiscal::isValid).toList();
assertEquals(List.of("12345678Z"), accepted);

long problems = inputs.stream().map(EspanaCodigoDeIdentificacionFiscal::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.ErrorKind;
import io.publicprojects.espana_codigo_de_identificacion_fiscal.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> EspanaCodigoDeIdentificacionFiscal.parse("\u00a72345678Z"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(EspanaCodigoDeIdentificacionFiscal.tryParse("\u00a72345678Z").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678Z` | `Optional.empty()` |
| `00000000T` | `Optional.empty()` |
| `00000022E` | `Optional.empty()` |
| `12345678A` | `Optional.of(ErrorKind.CHECKSUM)` |
| `12345678U` | `Optional.of(ErrorKind.CHECKSUM)` |
| `1234567Z` | `Optional.of(ErrorKind.LENGTH)` |
| `12345678z` | `Optional.of(ErrorKind.CHARACTERS)` |
| `X2345678Z` | `Optional.of(ErrorKind.STRUCTURE)` |
| `99111222J` | `Optional.empty()` |
| `99111222M` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§2345678Z` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Validation rules

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678z` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1234567Z` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `X2345678Z` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `12345678A` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EspanaCodigoDeIdentificacionFiscal.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `EspanaCodigoDeIdentificacionFiscal.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `EspanaCodigoDeIdentificacionFiscal.compact(String) : String` | The normalized form that is validated and stored. |
| `EspanaCodigoDeIdentificacionFiscal` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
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
- **Same as Rust.** Results match the Rust crate `espana-codigo-de-identificacion-fiscal` for every input.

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

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- [Specification](spec/index.md)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
