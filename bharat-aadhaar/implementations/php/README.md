# bharat-aadhaar-with-php

Validate the **Aadhaar** of **India** — आधार (Aadhaar) (भारत (Bhārat)) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`bharat-aadhaar`](https://github.com/publicprojects-io/bharat-aadhaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI); increasingly required to enrol in government health schemes such as Ayushman Bharat.

**Where to find it:** Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through the mAadhaar app and UIDAI's online portal.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Aadhaar |
| Native name | आधार (Aadhaar) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/bharat-aadhaar-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\BharatAadhaar`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\BharatAadhaar\BharatAadhaar;

// A well-formed value passes.
BharatAadhaar::validate('2341 2341 2346'); // null
BharatAadhaar::isValid('2341 2341 2346'); // true

// A malformed value fails with the rule it broke.
BharatAadhaar::validate('§341 2341 2346'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\BharatAadhaar\BharatAadhaar;

$typed = '2341 2341 2346';
if (BharatAadhaar::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\BharatAadhaar\BharatAadhaar;
use PublicProjects\BharatAadhaar\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = BharatAadhaar::validate('§341 2341 2346');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\BharatAadhaar\BharatAadhaar;

$id = BharatAadhaar::parse('2341 2341 2346');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 234123412346
// stored 12 characters
```

### 4. Normalize before storing

```php
use PublicProjects\BharatAadhaar\BharatAadhaar;

echo BharatAadhaar::compact('2341 2341 2346'), "\n";

// Prints:
// 234123412346
```

### 5. Check many values at once

```php
use PublicProjects\BharatAadhaar\BharatAadhaar;

$inputs = ['2341 2341 2346', '§341 2341 2346', ''];
$accepted = array_values(array_filter($inputs, BharatAadhaar::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\BharatAadhaar\BharatAadhaar;
use PublicProjects\BharatAadhaar\IdentifierException;

try {
    BharatAadhaar::parse('§341 2341 2346');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo BharatAadhaar::tryParse('§341 2341 2346') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2341 2341 2346` | `null` |
| `2345678901` | `ErrorKind::Length` |
| `23456789012x` | `ErrorKind::Characters` |
| `1341 2341 2346` | `ErrorKind::Structure` |
| `2341 2341 2345` | `ErrorKind::Checksum` |
| `§341 2341 2346` | `ErrorKind::Characters` |

## Format

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

## Validation rules

Twelve digits, the first 2 to 9, the last a Verhoeff check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `23456789012x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `2345678901` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1341 2341 2346` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `2341 2341 2345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BharatAadhaar::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `BharatAadhaar::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `BharatAadhaar::compact(string $value): string` | The normalized form that is validated and stored. |
| `BharatAadhaar` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `bharat-aadhaar` for every input.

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

- [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)
- [Specification](spec/index.md)
- Lily Design System `bharat-aadhaar-input` and `bharat-aadhaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
