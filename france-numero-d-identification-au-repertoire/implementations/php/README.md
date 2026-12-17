# france-numero-d-identification-au-repertoire-with-php

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust): same rules, same results.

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

```sh
composer require publicprojects/france-numero-d-identification-au-repertoire-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\FranceNumeroDIdentificationAuRepertoire`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\FranceNumeroDIdentificationAuRepertoire;

// A well-formed value passes.
FranceNumeroDIdentificationAuRepertoire::validate('2 55 08 14 168 025 38'); // null
FranceNumeroDIdentificationAuRepertoire::isValid('2 55 08 14 168 025 38'); // true

// A malformed value fails with the rule it broke.
FranceNumeroDIdentificationAuRepertoire::validate('§ 55 08 14 168 025 38'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\FranceNumeroDIdentificationAuRepertoire;

$typed = '2 55 08 14 168 025 38';
if (FranceNumeroDIdentificationAuRepertoire::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\FranceNumeroDIdentificationAuRepertoire;
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = FranceNumeroDIdentificationAuRepertoire::validate('§ 55 08 14 168 025 38');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\FranceNumeroDIdentificationAuRepertoire;

$id = FranceNumeroDIdentificationAuRepertoire::parse('2 55 08 14 168 025 38');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 255081416802538
// stored 15 characters
```

### 4. Normalize before storing

```php
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\FranceNumeroDIdentificationAuRepertoire;

echo FranceNumeroDIdentificationAuRepertoire::compact('2 55 08 14 168 025 38'), "\n";

// Prints:
// 255081416802538
```

### 5. Check many values at once

```php
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\FranceNumeroDIdentificationAuRepertoire;

$inputs = ['2 55 08 14 168 025 38', '§ 55 08 14 168 025 38', ''];
$accepted = array_values(array_filter($inputs, FranceNumeroDIdentificationAuRepertoire::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\FranceNumeroDIdentificationAuRepertoire;
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\IdentifierException;

try {
    FranceNumeroDIdentificationAuRepertoire::parse('§ 55 08 14 168 025 38');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo FranceNumeroDIdentificationAuRepertoire::tryParse('§ 55 08 14 168 025 38') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `null` |
| `185072C12345600` | `ErrorKind::Characters` |
| `1850775123456` | `ErrorKind::Length` |
| `1850775123456x1` | `ErrorKind::Characters` |
| `A55081416802538` | `ErrorKind::Structure` |
| `055081416802538` | `ErrorKind::Checksum` |
| `§ 55 08 14 168 025 38` | `ErrorKind::Characters` |

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `1850775123456` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `FranceNumeroDIdentificationAuRepertoire::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `FranceNumeroDIdentificationAuRepertoire::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `FranceNumeroDIdentificationAuRepertoire::compact(string $value): string` | The normalized form that is validated and stored. |
| `FranceNumeroDIdentificationAuRepertoire` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
composer install
vendor/bin/phpunit   # unit tests, worked examples and the README examples
```

## References

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
