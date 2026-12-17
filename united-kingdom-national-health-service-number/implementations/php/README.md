# united-kingdom-national-health-service-number-with-php

Validate the **National Health Service (NHS) Number** of **United Kingdom** in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`united-kingdom-national-health-service-number`](https://github.com/publicprojects-io/united-kingdom-national-health-service-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

**Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/united-kingdom-national-health-service-number-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\UnitedKingdomNationalHealthServiceNumber`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\UnitedKingdomNationalHealthServiceNumber;

// A well-formed value passes.
UnitedKingdomNationalHealthServiceNumber::validate('943 476 5919'); // null
UnitedKingdomNationalHealthServiceNumber::isValid('943 476 5919'); // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalHealthServiceNumber::validate('§43 476 5919'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\UnitedKingdomNationalHealthServiceNumber;

$typed = '943 476 5919';
if (UnitedKingdomNationalHealthServiceNumber::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\UnitedKingdomNationalHealthServiceNumber;
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = UnitedKingdomNationalHealthServiceNumber::validate('§43 476 5919');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\UnitedKingdomNationalHealthServiceNumber;

$id = UnitedKingdomNationalHealthServiceNumber::parse('943 476 5919');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 9434765919
// stored 10 characters
```

### 4. Normalize before storing

```php
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\UnitedKingdomNationalHealthServiceNumber;

echo UnitedKingdomNationalHealthServiceNumber::compact('943 476 5919'), "\n";

// Prints:
// 9434765919
```

### 5. Check many values at once

```php
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\UnitedKingdomNationalHealthServiceNumber;

$inputs = ['943 476 5919', '§43 476 5919', ''];
$accepted = array_values(array_filter($inputs, UnitedKingdomNationalHealthServiceNumber::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\UnitedKingdomNationalHealthServiceNumber;
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\IdentifierException;

try {
    UnitedKingdomNationalHealthServiceNumber::parse('§43 476 5919');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo UnitedKingdomNationalHealthServiceNumber::tryParse('§43 476 5919') === null ? 'null' : 'parsed', "\n";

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

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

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
| `UnitedKingdomNationalHealthServiceNumber::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `UnitedKingdomNationalHealthServiceNumber::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalHealthServiceNumber::compact(string $value): string` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalHealthServiceNumber` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-health-service-number` for every input.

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

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
