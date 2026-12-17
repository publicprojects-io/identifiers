# cesko-rodne-cislo-with-php

Validate the **Birth Number / National Identification Number** of **Czech Republic** — Rodné číslo (RČ) (Česko) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`cesko-rodne-cislo`](https://github.com/publicprojects-io/cesko-rodne-cislo/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

**Where to find it:** Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/cesko-rodne-cislo-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\CeskoRodneCislo`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\CeskoRodneCislo\CeskoRodneCislo;

// A well-formed value passes.
CeskoRodneCislo::validate('736028/5163'); // null
CeskoRodneCislo::isValid('736028/5163'); // true

// A malformed value fails with the rule it broke.
CeskoRodneCislo::validate('§36028/5163'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\CeskoRodneCislo\CeskoRodneCislo;

$typed = '736028/5163';
if (CeskoRodneCislo::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\CeskoRodneCislo\CeskoRodneCislo;
use PublicProjects\CeskoRodneCislo\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = CeskoRodneCislo::validate('§36028/5163');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\CeskoRodneCislo\CeskoRodneCislo;

$id = CeskoRodneCislo::parse('736028/5163');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 7360285163
// stored 10 characters
```

### 4. Normalize before storing

```php
use PublicProjects\CeskoRodneCislo\CeskoRodneCislo;

echo CeskoRodneCislo::compact('736028/5163'), "\n";

// Prints:
// 7360285163
```

### 5. Check many values at once

```php
use PublicProjects\CeskoRodneCislo\CeskoRodneCislo;

$inputs = ['736028/5163', '§36028/5163', ''];
$accepted = array_values(array_filter($inputs, CeskoRodneCislo::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\CeskoRodneCislo\CeskoRodneCislo;
use PublicProjects\CeskoRodneCislo\IdentifierException;

try {
    CeskoRodneCislo::parse('§36028/5163');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo CeskoRodneCislo::tryParse('§36028/5163') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `736028/5163` | `null` |
| `710319/2745` | `null` |
| `535319/123` | `null` |
| `710319/2746` | `ErrorKind::Checksum` |
| `711319/2745` | `ErrorKind::Date` |
| `710319/123` | `ErrorKind::Structure` |
| `71031927` | `ErrorKind::Length` |
| `530101/123` | `null` |
| `540101/123` | `ErrorKind::Structure` |
| `047101/0012` | `null` |
| `800101/0040` | `null` |
| `010229/0016` | `ErrorKind::Date` |
| `736028/5164` | `ErrorKind::Checksum` |
| `§36028/5163` | `ErrorKind::Characters` |

## Format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Validation rules

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§36028/5163` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `71031927` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `710319/123` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `711319/2745` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `710319/2746` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CeskoRodneCislo::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `CeskoRodneCislo::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `CeskoRodneCislo::compact(string $value): string` | The normalized form that is validated and stored. |
| `CeskoRodneCislo` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `cesko-rodne-cislo` for every input.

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

- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)
- [Specification](spec/index.md)
- Lily Design System `cesko-rodne-cislo-input` and `cesko-rodne-cislo-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
