# singapore-national-registration-identity-card-with-php

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`singapore-national-registration-identity-card`](https://github.com/publicprojects-io/singapore-national-registration-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/singapore-national-registration-identity-card-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\SingaporeNationalRegistrationIdentityCard`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\SingaporeNationalRegistrationIdentityCard\SingaporeNationalRegistrationIdentityCard;

// A well-formed value passes.
SingaporeNationalRegistrationIdentityCard::validate('S1234567D'); // null
SingaporeNationalRegistrationIdentityCard::isValid('S1234567D'); // true

// A malformed value fails with the rule it broke.
SingaporeNationalRegistrationIdentityCard::validate('§1234567D'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\SingaporeNationalRegistrationIdentityCard\SingaporeNationalRegistrationIdentityCard;

$typed = 'S1234567D';
if (SingaporeNationalRegistrationIdentityCard::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\SingaporeNationalRegistrationIdentityCard\SingaporeNationalRegistrationIdentityCard;
use PublicProjects\SingaporeNationalRegistrationIdentityCard\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = SingaporeNationalRegistrationIdentityCard::validate('§1234567D');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\SingaporeNationalRegistrationIdentityCard\SingaporeNationalRegistrationIdentityCard;

$id = SingaporeNationalRegistrationIdentityCard::parse('S1234567D');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// S1234567D
// stored 9 characters
```

### 4. Normalize before storing

```php
use PublicProjects\SingaporeNationalRegistrationIdentityCard\SingaporeNationalRegistrationIdentityCard;

echo SingaporeNationalRegistrationIdentityCard::compact('S1234567D'), "\n";

// Prints:
// S1234567D
```

### 5. Check many values at once

```php
use PublicProjects\SingaporeNationalRegistrationIdentityCard\SingaporeNationalRegistrationIdentityCard;

$inputs = ['S1234567D', '§1234567D', ''];
$accepted = array_values(array_filter($inputs, SingaporeNationalRegistrationIdentityCard::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\SingaporeNationalRegistrationIdentityCard\SingaporeNationalRegistrationIdentityCard;
use PublicProjects\SingaporeNationalRegistrationIdentityCard\IdentifierException;

try {
    SingaporeNationalRegistrationIdentityCard::parse('§1234567D');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo SingaporeNationalRegistrationIdentityCard::tryParse('§1234567D') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `S1234567D` | `null` |
| `T1234567J` | `null` |
| `F1234567N` | `null` |
| `G1234567X` | `null` |
| `S1234567` | `ErrorKind::Length` |
| `01234567D` | `ErrorKind::Structure` |
| `F1234567D` | `ErrorKind::Checksum` |
| `§1234567D` | `ErrorKind::Characters` |

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Validation rules

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567D` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `S1234567` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567D` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `F1234567D` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SingaporeNationalRegistrationIdentityCard::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `SingaporeNationalRegistrationIdentityCard::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `SingaporeNationalRegistrationIdentityCard::compact(string $value): string` | The normalized form that is validated and stored. |
| `SingaporeNationalRegistrationIdentityCard` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `singapore-national-registration-identity-card` for every input.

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

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
