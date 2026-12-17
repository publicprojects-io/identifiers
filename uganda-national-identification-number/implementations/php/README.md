# uganda-national-identification-number-with-php

Validate the **National Identification Number (NIN)** of **Uganda** in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`uganda-national-identification-number`](https://github.com/publicprojects-io/uganda-national-identification-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

**Where to find it:** Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

| | |
|---|---|
| Country | Uganda, ISO 3166 code `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/uganda-national-identification-number-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\UgandaNationalIdentificationNumber`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\UgandaNationalIdentificationNumber\UgandaNationalIdentificationNumber;

// A well-formed value passes.
UgandaNationalIdentificationNumber::validate('CM90123456ABCD'); // null
UgandaNationalIdentificationNumber::isValid('CM90123456ABCD'); // true

// A malformed value fails with the rule it broke.
UgandaNationalIdentificationNumber::validate('§M90123456ABCD'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\UgandaNationalIdentificationNumber\UgandaNationalIdentificationNumber;

$typed = 'CM90123456ABCD';
if (UgandaNationalIdentificationNumber::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\UgandaNationalIdentificationNumber\UgandaNationalIdentificationNumber;
use PublicProjects\UgandaNationalIdentificationNumber\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = UgandaNationalIdentificationNumber::validate('§M90123456ABCD');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\UgandaNationalIdentificationNumber\UgandaNationalIdentificationNumber;

$id = UgandaNationalIdentificationNumber::parse('CM90123456ABCD');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// CM90123456ABCD
// stored 14 characters
```

### 4. Normalize before storing

```php
use PublicProjects\UgandaNationalIdentificationNumber\UgandaNationalIdentificationNumber;

echo UgandaNationalIdentificationNumber::compact('CM90123456ABCD'), "\n";

// Prints:
// CM90123456ABCD
```

### 5. Check many values at once

```php
use PublicProjects\UgandaNationalIdentificationNumber\UgandaNationalIdentificationNumber;

$inputs = ['CM90123456ABCD', '§M90123456ABCD', ''];
$accepted = array_values(array_filter($inputs, UgandaNationalIdentificationNumber::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\UgandaNationalIdentificationNumber\UgandaNationalIdentificationNumber;
use PublicProjects\UgandaNationalIdentificationNumber\IdentifierException;

try {
    UgandaNationalIdentificationNumber::parse('§M90123456ABCD');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo UgandaNationalIdentificationNumber::tryParse('§M90123456ABCD') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `CM90123456ABCD` | `null` |
| `CM90123456ABC` | `ErrorKind::Length` |
| `C190123456ABCD` | `ErrorKind::Structure` |
| `CM9012345AABCD` | `ErrorKind::Structure` |
| `CF85012345678X` | `null` |
| `§M90123456ABCD` | `ErrorKind::Characters` |

## Format

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

## Validation rules

Fourteen characters issued by the National Identification and Registration Authority: two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§M90123456ABCD` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `CM90123456ABC` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `C190123456ABCD` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UgandaNationalIdentificationNumber::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `UgandaNationalIdentificationNumber::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `UgandaNationalIdentificationNumber::compact(string $value): string` | The normalized form that is validated and stored. |
| `UgandaNationalIdentificationNumber` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `uganda-national-identification-number` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `uganda-national-identification-number-input` and `uganda-national-identification-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
