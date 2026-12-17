# pakistan-computerized-national-identity-card-with-php

Validate the **Computerized National Identity Card Number (CNIC)** of **Pakistan** — قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) (پاکستان (Pākistān)) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`pakistan-computerized-national-identity-card`](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/pakistan-computerized-national-identity-card-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\PakistanComputerizedNationalIdentityCard`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\PakistanComputerizedNationalIdentityCard\PakistanComputerizedNationalIdentityCard;

// A well-formed value passes.
PakistanComputerizedNationalIdentityCard::validate('35202-1234567-1'); // null
PakistanComputerizedNationalIdentityCard::isValid('35202-1234567-1'); // true

// A malformed value fails with the rule it broke.
PakistanComputerizedNationalIdentityCard::validate('§5202-1234567-1'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\PakistanComputerizedNationalIdentityCard\PakistanComputerizedNationalIdentityCard;

$typed = '35202-1234567-1';
if (PakistanComputerizedNationalIdentityCard::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\PakistanComputerizedNationalIdentityCard\PakistanComputerizedNationalIdentityCard;
use PublicProjects\PakistanComputerizedNationalIdentityCard\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = PakistanComputerizedNationalIdentityCard::validate('§5202-1234567-1');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\PakistanComputerizedNationalIdentityCard\PakistanComputerizedNationalIdentityCard;

$id = PakistanComputerizedNationalIdentityCard::parse('35202-1234567-1');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 3520212345671
// stored 13 characters
```

### 4. Normalize before storing

```php
use PublicProjects\PakistanComputerizedNationalIdentityCard\PakistanComputerizedNationalIdentityCard;

echo PakistanComputerizedNationalIdentityCard::compact('35202-1234567-1'), "\n";

// Prints:
// 3520212345671
```

### 5. Check many values at once

```php
use PublicProjects\PakistanComputerizedNationalIdentityCard\PakistanComputerizedNationalIdentityCard;

$inputs = ['35202-1234567-1', '§5202-1234567-1', ''];
$accepted = array_values(array_filter($inputs, PakistanComputerizedNationalIdentityCard::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\PakistanComputerizedNationalIdentityCard\PakistanComputerizedNationalIdentityCard;
use PublicProjects\PakistanComputerizedNationalIdentityCard\IdentifierException;

try {
    PakistanComputerizedNationalIdentityCard::parse('§5202-1234567-1');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo PakistanComputerizedNationalIdentityCard::tryParse('§5202-1234567-1') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `35202-1234567-1` | `null` |
| `352021234567` | `ErrorKind::Length` |
| `0520212345671` | `ErrorKind::Structure` |
| `§5202-1234567-1` | `ErrorKind::Characters` |

## Format

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

## Validation rules

Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§5202-1234567-1` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `352021234567` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0520212345671` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PakistanComputerizedNationalIdentityCard::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `PakistanComputerizedNationalIdentityCard::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `PakistanComputerizedNationalIdentityCard::compact(string $value): string` | The normalized form that is validated and stored. |
| `PakistanComputerizedNationalIdentityCard` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `pakistan-computerized-national-identity-card` for every input.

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

- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `pakistan-computerized-national-identity-card-input` and `pakistan-computerized-national-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
