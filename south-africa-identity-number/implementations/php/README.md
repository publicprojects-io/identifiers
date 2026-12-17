# south-africa-identity-number-with-php

Validate the **South African Identity Number** of **South Africa** in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`south-africa-identity-number`](https://github.com/publicprojects-io/south-africa-identity-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

**Where to find it:** Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

| | |
|---|---|
| Country | South Africa, ISO 3166 code `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/south-africa-identity-number-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\SouthAfricaIdentityNumber`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\SouthAfricaIdentityNumber\SouthAfricaIdentityNumber;

// A well-formed value passes.
SouthAfricaIdentityNumber::validate('8001015009087'); // null
SouthAfricaIdentityNumber::isValid('8001015009087'); // true

// A malformed value fails with the rule it broke.
SouthAfricaIdentityNumber::validate('§001015009087'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\SouthAfricaIdentityNumber\SouthAfricaIdentityNumber;

$typed = '8001015009087';
if (SouthAfricaIdentityNumber::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\SouthAfricaIdentityNumber\SouthAfricaIdentityNumber;
use PublicProjects\SouthAfricaIdentityNumber\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = SouthAfricaIdentityNumber::validate('§001015009087');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\SouthAfricaIdentityNumber\SouthAfricaIdentityNumber;

$id = SouthAfricaIdentityNumber::parse('8001015009087');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 8001015009087
// stored 13 characters
```

### 4. Normalize before storing

```php
use PublicProjects\SouthAfricaIdentityNumber\SouthAfricaIdentityNumber;

echo SouthAfricaIdentityNumber::compact('8001015009087'), "\n";

// Prints:
// 8001015009087
```

### 5. Check many values at once

```php
use PublicProjects\SouthAfricaIdentityNumber\SouthAfricaIdentityNumber;

$inputs = ['8001015009087', '§001015009087', ''];
$accepted = array_values(array_filter($inputs, SouthAfricaIdentityNumber::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\SouthAfricaIdentityNumber\SouthAfricaIdentityNumber;
use PublicProjects\SouthAfricaIdentityNumber\IdentifierException;

try {
    SouthAfricaIdentityNumber::parse('§001015009087');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo SouthAfricaIdentityNumber::tryParse('§001015009087') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8001015009087` | `null` |
| `8001015009086` | `ErrorKind::Checksum` |
| `8013015009087` | `ErrorKind::Date` |
| `800101500908` | `ErrorKind::Length` |
| `800101500908x` | `ErrorKind::Characters` |
| `8001015009287` | `ErrorKind::Structure` |
| `§001015009087` | `ErrorKind::Characters` |

## Format

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit, and a Luhn check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101500908x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `800101500908` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `8013015009087` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `8001015009287` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8001015009086` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SouthAfricaIdentityNumber::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `SouthAfricaIdentityNumber::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `SouthAfricaIdentityNumber::compact(string $value): string` | The normalized form that is validated and stored. |
| `SouthAfricaIdentityNumber` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `south-africa-identity-number` for every input.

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

- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)
- [Specification](spec/index.md)
- Lily Design System `south-africa-identity-number-input` and `south-africa-identity-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
