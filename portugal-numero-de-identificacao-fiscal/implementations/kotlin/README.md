# portugal-numero-de-identificacao-fiscal-with-kotlin

Validate the **Tax Identification Number (NIF)** of **Portugal** — Número de Identificação Fiscal (NIF) (Portugal) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`portugal-numero-de-identificacao-fiscal`](https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

**Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

| | |
|---|---|
| Country | Portugal, ISO 3166 code `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:portugal-numero-de-identificacao-fiscal-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>portugal-numero-de-identificacao-fiscal-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.portugal_numero_de_identificacao_fiscal`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.portugal_numero_de_identificacao_fiscal.PortugalNumeroDeIdentificacaoFiscal

// A well-formed value passes.
PortugalNumeroDeIdentificacaoFiscal.validate("123456789") // null
PortugalNumeroDeIdentificacaoFiscal.isValid("123456789") // true

// A malformed value fails with the rule it broke.
PortugalNumeroDeIdentificacaoFiscal.validate("\u00a723456789") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.portugal_numero_de_identificacao_fiscal.PortugalNumeroDeIdentificacaoFiscal
import io.publicprojects.portugal_numero_de_identificacao_fiscal.ErrorKind
import io.publicprojects.portugal_numero_de_identificacao_fiscal.IdentifierException
import kotlin.test.*

val typed = "123456789"
if (PortugalNumeroDeIdentificacaoFiscal.validate(typed) == null) {
    // Accept the value.
}
assertTrue(PortugalNumeroDeIdentificacaoFiscal.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.portugal_numero_de_identificacao_fiscal.PortugalNumeroDeIdentificacaoFiscal
import io.publicprojects.portugal_numero_de_identificacao_fiscal.ErrorKind
import io.publicprojects.portugal_numero_de_identificacao_fiscal.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = PortugalNumeroDeIdentificacaoFiscal.validate("\u00a723456789")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.portugal_numero_de_identificacao_fiscal.PortugalNumeroDeIdentificacaoFiscal
import io.publicprojects.portugal_numero_de_identificacao_fiscal.ErrorKind
import io.publicprojects.portugal_numero_de_identificacao_fiscal.IdentifierException
import kotlin.test.*

val id = PortugalNumeroDeIdentificacaoFiscal.parse("123456789")
assertEquals("123456789", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.portugal_numero_de_identificacao_fiscal.PortugalNumeroDeIdentificacaoFiscal
import io.publicprojects.portugal_numero_de_identificacao_fiscal.ErrorKind
import io.publicprojects.portugal_numero_de_identificacao_fiscal.IdentifierException
import kotlin.test.*

assertEquals("123456789", PortugalNumeroDeIdentificacaoFiscal.compact("123456789"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.portugal_numero_de_identificacao_fiscal.PortugalNumeroDeIdentificacaoFiscal
import io.publicprojects.portugal_numero_de_identificacao_fiscal.ErrorKind
import io.publicprojects.portugal_numero_de_identificacao_fiscal.IdentifierException
import kotlin.test.*

val inputs = listOf("123456789", "\u00a723456789", "")
val accepted = inputs.filter { PortugalNumeroDeIdentificacaoFiscal.isValid(it) }
assertEquals(listOf("123456789"), accepted)

val problems = inputs.mapNotNull { PortugalNumeroDeIdentificacaoFiscal.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.portugal_numero_de_identificacao_fiscal.PortugalNumeroDeIdentificacaoFiscal
import io.publicprojects.portugal_numero_de_identificacao_fiscal.ErrorKind
import io.publicprojects.portugal_numero_de_identificacao_fiscal.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { PortugalNumeroDeIdentificacaoFiscal.parse("\u00a723456789") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(PortugalNumeroDeIdentificacaoFiscal.parseOrNull("\u00a723456789"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123456789` | `null` |
| `123456788` | `ErrorKind.CHECKSUM` |
| `12345678` | `ErrorKind.LENGTH` |
| `12345678x` | `ErrorKind.CHARACTERS` |
| `200000080` | `null` |
| `200000020` | `null` |
| `123456780` | `ErrorKind.CHECKSUM` |
| `§23456789` | `ErrorKind.CHARACTERS` |

## Format

9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

## Validation rules

Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `12345678` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456788` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PortugalNumeroDeIdentificacaoFiscal.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `PortugalNumeroDeIdentificacaoFiscal.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `PortugalNumeroDeIdentificacaoFiscal.compact(value: String): String` | The normalized form that is validated and stored. |
| `PortugalNumeroDeIdentificacaoFiscal` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `PortugalNumeroDeIdentificacaoFiscal` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
- **Same as Rust.** Results match the Rust crate `portugal-numero-de-identificacao-fiscal` for every input.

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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- [Specification](spec/index.md)
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
