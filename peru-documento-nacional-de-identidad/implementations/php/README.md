# peru-documento-nacional-de-identidad-with-php

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/peru-documento-nacional-de-identidad-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\PeruDocumentoNacionalDeIdentidad`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\PeruDocumentoNacionalDeIdentidad\PeruDocumentoNacionalDeIdentidad;

// A well-formed value passes.
PeruDocumentoNacionalDeIdentidad::validate('10117410-2'); // null
PeruDocumentoNacionalDeIdentidad::isValid('10117410-2'); // true

// A malformed value fails with the rule it broke.
PeruDocumentoNacionalDeIdentidad::validate('§0117410-2'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\PeruDocumentoNacionalDeIdentidad\PeruDocumentoNacionalDeIdentidad;

$typed = '10117410-2';
if (PeruDocumentoNacionalDeIdentidad::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\PeruDocumentoNacionalDeIdentidad\PeruDocumentoNacionalDeIdentidad;
use PublicProjects\PeruDocumentoNacionalDeIdentidad\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = PeruDocumentoNacionalDeIdentidad::validate('§0117410-2');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\PeruDocumentoNacionalDeIdentidad\PeruDocumentoNacionalDeIdentidad;

$id = PeruDocumentoNacionalDeIdentidad::parse('10117410-2');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 101174102
// stored 9 characters
```

### 4. Normalize before storing

```php
use PublicProjects\PeruDocumentoNacionalDeIdentidad\PeruDocumentoNacionalDeIdentidad;

echo PeruDocumentoNacionalDeIdentidad::compact('10117410-2'), "\n";

// Prints:
// 101174102
```

### 5. Check many values at once

```php
use PublicProjects\PeruDocumentoNacionalDeIdentidad\PeruDocumentoNacionalDeIdentidad;

$inputs = ['10117410-2', '§0117410-2', ''];
$accepted = array_values(array_filter($inputs, PeruDocumentoNacionalDeIdentidad::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\PeruDocumentoNacionalDeIdentidad\PeruDocumentoNacionalDeIdentidad;
use PublicProjects\PeruDocumentoNacionalDeIdentidad\IdentifierException;

try {
    PeruDocumentoNacionalDeIdentidad::parse('§0117410-2');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo PeruDocumentoNacionalDeIdentidad::tryParse('§0117410-2') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10117410-2` | `null` |
| `10117410` | `null` |
| `10117410-G` | `null` |
| `10117410-3` | `ErrorKind::Checksum` |
| `1011741020` | `ErrorKind::Length` |
| `§0117410-2` | `ErrorKind::Characters` |

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Validation rules

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0117410-2` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `1011741020` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `10117410-3` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PeruDocumentoNacionalDeIdentidad::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `PeruDocumentoNacionalDeIdentidad::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `PeruDocumentoNacionalDeIdentidad::compact(string $value): string` | The normalized form that is validated and stored. |
| `PeruDocumentoNacionalDeIdentidad` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
| `ErrorKind` | A string-backed enum: `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `InvalidArgumentException`. |

Every method takes a `string` under `declare(strict_types=1)`; a non-string is a `TypeError`, not invalid data. Full documentation is in the PHPDoc comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the PHPDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `declare(strict_types=1)` in every file; checked by PHPStan at its highest level; the class is final and immutable.
- **Bytes, like Rust.** PHP strings are bytes, as Rust's are, so the validator reads them byte by byte with ASCII-only tests; no `mbstring` needed.
- **Same as Rust.** Results match the Rust crate `peru-documento-nacional-de-identidad` for every input.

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
composer install
vendor/bin/phpunit   # unit tests, worked examples and the README examples
```

## References

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- [Specification](spec/index.md)
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
