# indonesia-nomor-induk-kependudukan-with-php

Validate the **Population Identification Number (NIK)** of **Indonesia** — Nomor Induk Kependudukan (NIK) (Indonesia) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`indonesia-nomor-induk-kependudukan`](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

**Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

| | |
|---|---|
| Country | Indonesia, ISO 3166 code `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/indonesia-nomor-induk-kependudukan-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\IndonesiaNomorIndukKependudukan`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\IndonesiaNomorIndukKependudukan\IndonesiaNomorIndukKependudukan;

// A well-formed value passes.
IndonesiaNomorIndukKependudukan::validate('3171 0145 0180 0001'); // null
IndonesiaNomorIndukKependudukan::isValid('3171 0145 0180 0001'); // true

// A malformed value fails with the rule it broke.
IndonesiaNomorIndukKependudukan::validate('§171 0145 0180 0001'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\IndonesiaNomorIndukKependudukan\IndonesiaNomorIndukKependudukan;

$typed = '3171 0145 0180 0001';
if (IndonesiaNomorIndukKependudukan::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\IndonesiaNomorIndukKependudukan\IndonesiaNomorIndukKependudukan;
use PublicProjects\IndonesiaNomorIndukKependudukan\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = IndonesiaNomorIndukKependudukan::validate('§171 0145 0180 0001');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\IndonesiaNomorIndukKependudukan\IndonesiaNomorIndukKependudukan;

$id = IndonesiaNomorIndukKependudukan::parse('3171 0145 0180 0001');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 3171014501800001
// stored 16 characters
```

### 4. Normalize before storing

```php
use PublicProjects\IndonesiaNomorIndukKependudukan\IndonesiaNomorIndukKependudukan;

echo IndonesiaNomorIndukKependudukan::compact('3171 0145 0180 0001'), "\n";

// Prints:
// 3171014501800001
```

### 5. Check many values at once

```php
use PublicProjects\IndonesiaNomorIndukKependudukan\IndonesiaNomorIndukKependudukan;

$inputs = ['3171 0145 0180 0001', '§171 0145 0180 0001', ''];
$accepted = array_values(array_filter($inputs, IndonesiaNomorIndukKependudukan::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\IndonesiaNomorIndukKependudukan\IndonesiaNomorIndukKependudukan;
use PublicProjects\IndonesiaNomorIndukKependudukan\IdentifierException;

try {
    IndonesiaNomorIndukKependudukan::parse('§171 0145 0180 0001');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo IndonesiaNomorIndukKependudukan::tryParse('§171 0145 0180 0001') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3171 0145 0180 0001` | `null` |
| `3171010110800001` | `null` |
| `3171015110800001` | `null` |
| `3171013110800001` | `null` |
| `3171011113800001` | `ErrorKind::Date` |
| `317101011080000` | `ErrorKind::Length` |
| `0071014501800001` | `ErrorKind::Structure` |
| `§171 0145 0180 0001` | `ErrorKind::Characters` |

## Format

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

## Validation rules

Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§171 0145 0180 0001` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `317101011080000` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0071014501800001` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `3171011113800001` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `IndonesiaNomorIndukKependudukan::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `IndonesiaNomorIndukKependudukan::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `IndonesiaNomorIndukKependudukan::compact(string $value): string` | The normalized form that is validated and stored. |
| `IndonesiaNomorIndukKependudukan` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `indonesia-nomor-induk-kependudukan` for every input.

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

- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)
- [Specification](spec/index.md)
- Lily Design System `indonesia-nomor-induk-kependudukan-input` and `indonesia-nomor-induk-kependudukan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
