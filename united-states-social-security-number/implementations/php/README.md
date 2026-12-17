# united-states-social-security-number-with-php

Validate the **Social Security Number (SSN)** of **United States** in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/united-states-social-security-number-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\UnitedStatesSocialSecurityNumber`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\UnitedStatesSocialSecurityNumber\UnitedStatesSocialSecurityNumber;

// A well-formed value passes.
UnitedStatesSocialSecurityNumber::validate('123-45-6789'); // null
UnitedStatesSocialSecurityNumber::isValid('123-45-6789'); // true

// A malformed value fails with the rule it broke.
UnitedStatesSocialSecurityNumber::validate('§23-45-6789'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\UnitedStatesSocialSecurityNumber\UnitedStatesSocialSecurityNumber;

$typed = '123-45-6789';
if (UnitedStatesSocialSecurityNumber::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\UnitedStatesSocialSecurityNumber\UnitedStatesSocialSecurityNumber;
use PublicProjects\UnitedStatesSocialSecurityNumber\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = UnitedStatesSocialSecurityNumber::validate('§23-45-6789');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\UnitedStatesSocialSecurityNumber\UnitedStatesSocialSecurityNumber;

$id = UnitedStatesSocialSecurityNumber::parse('123-45-6789');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 123456789
// stored 9 characters
```

### 4. Normalize before storing

```php
use PublicProjects\UnitedStatesSocialSecurityNumber\UnitedStatesSocialSecurityNumber;

echo UnitedStatesSocialSecurityNumber::compact('123-45-6789'), "\n";

// Prints:
// 123456789
```

### 5. Check many values at once

```php
use PublicProjects\UnitedStatesSocialSecurityNumber\UnitedStatesSocialSecurityNumber;

$inputs = ['123-45-6789', '§23-45-6789', ''];
$accepted = array_values(array_filter($inputs, UnitedStatesSocialSecurityNumber::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\UnitedStatesSocialSecurityNumber\UnitedStatesSocialSecurityNumber;
use PublicProjects\UnitedStatesSocialSecurityNumber\IdentifierException;

try {
    UnitedStatesSocialSecurityNumber::parse('§23-45-6789');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo UnitedStatesSocialSecurityNumber::tryParse('§23-45-6789') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-45-6789` | `null` |
| `899-99-9999` | `null` |
| `000-12-3456` | `ErrorKind::Structure` |
| `666-12-3456` | `ErrorKind::Structure` |
| `900-12-3456` | `ErrorKind::Structure` |
| `123-00-6789` | `ErrorKind::Structure` |
| `123-45-0000` | `ErrorKind::Structure` |
| `123-45-678` | `ErrorKind::Length` |
| `123-45-678x` | `ErrorKind::Characters` |
| `000-45-6789` | `ErrorKind::Structure` |
| `666-45-6789` | `ErrorKind::Structure` |
| `900-45-6789` | `ErrorKind::Structure` |
| `§23-45-6789` | `ErrorKind::Characters` |

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `123-45-678` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedStatesSocialSecurityNumber::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `UnitedStatesSocialSecurityNumber::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `UnitedStatesSocialSecurityNumber::compact(string $value): string` | The normalized form that is validated and stored. |
| `UnitedStatesSocialSecurityNumber` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `united-states-social-security-number` for every input.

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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
