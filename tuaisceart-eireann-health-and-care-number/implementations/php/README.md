# tuaisceart-eireann-health-and-care-number-with-php

Validate the **Health and Care (H&C) Number** of **Tuaisceart Eireann** — Health and Care (H&C) Number (Tuaisceart Eireann / Tuaisceart Éireann) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`tuaisceart-eireann-health-and-care-number`](https://github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

**Where to find it:** HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

| | |
|---|---|
| Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann), ISO 3166 code `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/tuaisceart-eireann-health-and-care-number-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\TuaisceartEireannHealthAndCareNumber`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\TuaisceartEireannHealthAndCareNumber\TuaisceartEireannHealthAndCareNumber;

// A well-formed value passes.
TuaisceartEireannHealthAndCareNumber::validate('943 476 5919'); // null
TuaisceartEireannHealthAndCareNumber::isValid('943 476 5919'); // true

// A malformed value fails with the rule it broke.
TuaisceartEireannHealthAndCareNumber::validate('§43 476 5919'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\TuaisceartEireannHealthAndCareNumber\TuaisceartEireannHealthAndCareNumber;

$typed = '943 476 5919';
if (TuaisceartEireannHealthAndCareNumber::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\TuaisceartEireannHealthAndCareNumber\TuaisceartEireannHealthAndCareNumber;
use PublicProjects\TuaisceartEireannHealthAndCareNumber\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = TuaisceartEireannHealthAndCareNumber::validate('§43 476 5919');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\TuaisceartEireannHealthAndCareNumber\TuaisceartEireannHealthAndCareNumber;

$id = TuaisceartEireannHealthAndCareNumber::parse('943 476 5919');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 9434765919
// stored 10 characters
```

### 4. Normalize before storing

```php
use PublicProjects\TuaisceartEireannHealthAndCareNumber\TuaisceartEireannHealthAndCareNumber;

echo TuaisceartEireannHealthAndCareNumber::compact('943 476 5919'), "\n";

// Prints:
// 9434765919
```

### 5. Check many values at once

```php
use PublicProjects\TuaisceartEireannHealthAndCareNumber\TuaisceartEireannHealthAndCareNumber;

$inputs = ['943 476 5919', '§43 476 5919', ''];
$accepted = array_values(array_filter($inputs, TuaisceartEireannHealthAndCareNumber::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\TuaisceartEireannHealthAndCareNumber\TuaisceartEireannHealthAndCareNumber;
use PublicProjects\TuaisceartEireannHealthAndCareNumber\IdentifierException;

try {
    TuaisceartEireannHealthAndCareNumber::parse('§43 476 5919');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo TuaisceartEireannHealthAndCareNumber::tryParse('§43 476 5919') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `null` |
| `9434765919` | `null` |
| `943 476 5900` | `null` |
| `999 999 9999` | `null` |
| `943 476 5918` | `ErrorKind::Checksum` |
| `943 476 5960` | `ErrorKind::Checksum` |
| `943 476 591` | `ErrorKind::Length` |
| `943 476 59190` | `ErrorKind::Length` |
| `943 476 591X` | `ErrorKind::Characters` |
| (empty string) | `ErrorKind::Characters` |
| `9434765080` | `null` |
| `9434765030` | `ErrorKind::Checksum` |
| `9434765918` | `ErrorKind::Checksum` |
| `§43 476 5919` | `ErrorKind::Characters` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `943 476 591` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `TuaisceartEireannHealthAndCareNumber::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `TuaisceartEireannHealthAndCareNumber::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `TuaisceartEireannHealthAndCareNumber::compact(string $value): string` | The normalized form that is validated and stored. |
| `TuaisceartEireannHealthAndCareNumber` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `tuaisceart-eireann-health-and-care-number` for every input.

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

- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))
- [Specification](spec/index.md)
- Lily Design System `tuaisceart-eireann-health-and-care-number-input` and `tuaisceart-eireann-health-and-care-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
