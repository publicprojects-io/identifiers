# ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-php

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;

// A well-formed value passes.
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate('31234567890123'); // null
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::isValid('31234567890123'); // true

// A malformed value fails with the rule it broke.
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate('§1234567890123'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;

$typed = '31234567890123';
if (OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate('§1234567890123');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;

$id = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::parse('31234567890123');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 31234567890123
// stored 14 characters
```

### 4. Normalize before storing

```php
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;

echo OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact('31234567890123'), "\n";

// Prints:
// 31234567890123
```

### 5. Check many values at once

```php
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;

$inputs = ['31234567890123', '§1234567890123', ''];
$accepted = array_values(array_filter($inputs, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\IdentifierException;

try {
    OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::parse('§1234567890123');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::tryParse('§1234567890123') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `31234567890123` | `null` |
| `3123456789012` | `ErrorKind::Length` |
| `01234567890123` | `ErrorKind::Structure` |
| `§1234567890123` | `ErrorKind::Characters` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `3123456789012` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact(string $value): string` | The normalized form that is validated and stored. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
composer install
vendor/bin/phpunit   # unit tests, worked examples and the README examples
```

## References

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
