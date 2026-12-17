# hong-kong-identity-card-with-php

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/hong-kong-identity-card-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\HongKongIdentityCard`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\HongKongIdentityCard\HongKongIdentityCard;

// A well-formed value passes.
HongKongIdentityCard::validate('A123456(3)'); // null
HongKongIdentityCard::isValid('A123456(3)'); // true

// A malformed value fails with the rule it broke.
HongKongIdentityCard::validate('§123456(3)'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\HongKongIdentityCard\HongKongIdentityCard;

$typed = 'A123456(3)';
if (HongKongIdentityCard::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\HongKongIdentityCard\HongKongIdentityCard;
use PublicProjects\HongKongIdentityCard\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = HongKongIdentityCard::validate('§123456(3)');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\HongKongIdentityCard\HongKongIdentityCard;

$id = HongKongIdentityCard::parse('A123456(3)');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// A1234563
// stored 8 characters
```

### 4. Normalize before storing

```php
use PublicProjects\HongKongIdentityCard\HongKongIdentityCard;

echo HongKongIdentityCard::compact('A123456(3)'), "\n";

// Prints:
// A1234563
```

### 5. Check many values at once

```php
use PublicProjects\HongKongIdentityCard\HongKongIdentityCard;

$inputs = ['A123456(3)', '§123456(3)', ''];
$accepted = array_values(array_filter($inputs, HongKongIdentityCard::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\HongKongIdentityCard\HongKongIdentityCard;
use PublicProjects\HongKongIdentityCard\IdentifierException;

try {
    HongKongIdentityCard::parse('§123456(3)');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo HongKongIdentityCard::tryParse('§123456(3)') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456(3)` | `null` |
| `A1234563` | `null` |
| `A123456(4)` | `ErrorKind::Checksum` |
| `123456AB(3)` | `ErrorKind::Structure` |
| `A12345(3)` | `ErrorKind::Length` |
| `a123456(3)` | `ErrorKind::Characters` |
| `AB123402(A)` | `null` |
| `A123404(0)` | `null` |
| `ABC12345(6)` | `ErrorKind::Structure` |
| `A123456(B)` | `ErrorKind::Structure` |
| `§123456(3)` | `ErrorKind::Characters` |

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Validation rules

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `a123456(3)` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `123456AB(3)` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `A12345(3)` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456(4)` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `HongKongIdentityCard::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `HongKongIdentityCard::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `HongKongIdentityCard::compact(string $value): string` | The normalized form that is validated and stored. |
| `HongKongIdentityCard` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `hong-kong-identity-card` for every input.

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

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- [Specification](spec/index.md)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
