# latvija-personas-kods-with-php

Validate the **Personal Code** of **Latvia** — Personas kods (Latvija) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

**Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

| | |
|---|---|
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/latvija-personas-kods-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\LatvijaPersonasKods`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\LatvijaPersonasKods\LatvijaPersonasKods;

// A well-formed value passes.
LatvijaPersonasKods::validate('161175-19997'); // null
LatvijaPersonasKods::isValid('161175-19997'); // true

// A malformed value fails with the rule it broke.
LatvijaPersonasKods::validate('§61175-19997'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\LatvijaPersonasKods\LatvijaPersonasKods;

$typed = '161175-19997';
if (LatvijaPersonasKods::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\LatvijaPersonasKods\LatvijaPersonasKods;
use PublicProjects\LatvijaPersonasKods\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = LatvijaPersonasKods::validate('§61175-19997');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\LatvijaPersonasKods\LatvijaPersonasKods;

$id = LatvijaPersonasKods::parse('161175-19997');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 16117519997
// stored 11 characters
```

### 4. Normalize before storing

```php
use PublicProjects\LatvijaPersonasKods\LatvijaPersonasKods;

echo LatvijaPersonasKods::compact('161175-19997'), "\n";

// Prints:
// 16117519997
```

### 5. Check many values at once

```php
use PublicProjects\LatvijaPersonasKods\LatvijaPersonasKods;

$inputs = ['161175-19997', '§61175-19997', ''];
$accepted = array_values(array_filter($inputs, LatvijaPersonasKods::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\LatvijaPersonasKods\LatvijaPersonasKods;
use PublicProjects\LatvijaPersonasKods\IdentifierException;

try {
    LatvijaPersonasKods::parse('§61175-19997');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo LatvijaPersonasKods::tryParse('§61175-19997') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `161175-19997` | `null` |
| `32123456789` | `null` |
| `161175-19998` | `ErrorKind::Checksum` |
| `311175-19997` | `ErrorKind::Date` |
| `161175-39997` | `ErrorKind::Structure` |
| `161175-1999` | `ErrorKind::Length` |
| `161175-1999x` | `ErrorKind::Characters` |
| `32009999999` | `null` |
| `290200-20017` | `null` |
| `290200-00017` | `ErrorKind::Date` |
| `§61175-19997` | `ErrorKind::Characters` |

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Validation rules

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `161175-1999x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `161175-1999` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `161175-39997` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `311175-19997` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `161175-19998` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LatvijaPersonasKods::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `LatvijaPersonasKods::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `LatvijaPersonasKods::compact(string $value): string` | The normalized form that is validated and stored. |
| `LatvijaPersonasKods` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `latvija-personas-kods` for every input.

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

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- [Specification](spec/index.md)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
