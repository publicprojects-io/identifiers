# luxembourg-matricule-with-php

Validate the **National Identification Number (Matricule)** of **Luxembourg** — Numéro d'Identification Nationale (Matricule) (Luxembourg) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`luxembourg-matricule`](https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

| | |
|---|---|
| Country | Luxembourg, ISO 3166 code `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/luxembourg-matricule-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\LuxembourgMatricule`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\LuxembourgMatricule\LuxembourgMatricule;

// A well-formed value passes.
LuxembourgMatricule::validate('1893 1201 05732'); // null
LuxembourgMatricule::isValid('1893 1201 05732'); // true

// A malformed value fails with the rule it broke.
LuxembourgMatricule::validate('§893 1201 05732'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\LuxembourgMatricule\LuxembourgMatricule;

$typed = '1893 1201 05732';
if (LuxembourgMatricule::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\LuxembourgMatricule\LuxembourgMatricule;
use PublicProjects\LuxembourgMatricule\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = LuxembourgMatricule::validate('§893 1201 05732');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\LuxembourgMatricule\LuxembourgMatricule;

$id = LuxembourgMatricule::parse('1893 1201 05732');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 1893120105732
// stored 13 characters
```

### 4. Normalize before storing

```php
use PublicProjects\LuxembourgMatricule\LuxembourgMatricule;

echo LuxembourgMatricule::compact('1893 1201 05732'), "\n";

// Prints:
// 1893120105732
```

### 5. Check many values at once

```php
use PublicProjects\LuxembourgMatricule\LuxembourgMatricule;

$inputs = ['1893 1201 05732', '§893 1201 05732', ''];
$accepted = array_values(array_filter($inputs, LuxembourgMatricule::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\LuxembourgMatricule\LuxembourgMatricule;
use PublicProjects\LuxembourgMatricule\IdentifierException;

try {
    LuxembourgMatricule::parse('§893 1201 05732');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo LuxembourgMatricule::tryParse('§893 1201 05732') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1893 1201 05732` | `null` |
| `1893120105742` | `ErrorKind::Checksum` |
| `1893120105733` | `ErrorKind::Checksum` |
| `1893130105732` | `ErrorKind::Date` |
| `189312010573` | `ErrorKind::Length` |
| `§893 1201 05732` | `ErrorKind::Characters` |

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Validation rules

Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§893 1201 05732` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `189312010573` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `1893130105732` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1893120105742` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LuxembourgMatricule::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `LuxembourgMatricule::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `LuxembourgMatricule::compact(string $value): string` | The normalized form that is validated and stored. |
| `LuxembourgMatricule` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `luxembourg-matricule` for every input.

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

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- [Specification](spec/index.md)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
