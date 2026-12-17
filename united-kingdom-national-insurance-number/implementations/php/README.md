# united-kingdom-national-insurance-number-with-php

Validate the **National Insurance Number (NINO)** of **United Kingdom** in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/united-kingdom-national-insurance-number-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\UnitedKingdomNationalInsuranceNumber`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\UnitedKingdomNationalInsuranceNumber\UnitedKingdomNationalInsuranceNumber;

// A well-formed value passes.
UnitedKingdomNationalInsuranceNumber::validate('AB 12 34 56 C'); // null
UnitedKingdomNationalInsuranceNumber::isValid('AB 12 34 56 C'); // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalInsuranceNumber::validate('§B 12 34 56 C'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\UnitedKingdomNationalInsuranceNumber\UnitedKingdomNationalInsuranceNumber;

$typed = 'AB 12 34 56 C';
if (UnitedKingdomNationalInsuranceNumber::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\UnitedKingdomNationalInsuranceNumber\UnitedKingdomNationalInsuranceNumber;
use PublicProjects\UnitedKingdomNationalInsuranceNumber\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = UnitedKingdomNationalInsuranceNumber::validate('§B 12 34 56 C');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\UnitedKingdomNationalInsuranceNumber\UnitedKingdomNationalInsuranceNumber;

$id = UnitedKingdomNationalInsuranceNumber::parse('AB 12 34 56 C');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// AB123456C
// stored 9 characters
```

### 4. Normalize before storing

```php
use PublicProjects\UnitedKingdomNationalInsuranceNumber\UnitedKingdomNationalInsuranceNumber;

echo UnitedKingdomNationalInsuranceNumber::compact('AB 12 34 56 C'), "\n";

// Prints:
// AB123456C
```

### 5. Check many values at once

```php
use PublicProjects\UnitedKingdomNationalInsuranceNumber\UnitedKingdomNationalInsuranceNumber;

$inputs = ['AB 12 34 56 C', '§B 12 34 56 C', ''];
$accepted = array_values(array_filter($inputs, UnitedKingdomNationalInsuranceNumber::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\UnitedKingdomNationalInsuranceNumber\UnitedKingdomNationalInsuranceNumber;
use PublicProjects\UnitedKingdomNationalInsuranceNumber\IdentifierException;

try {
    UnitedKingdomNationalInsuranceNumber::parse('§B 12 34 56 C');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo UnitedKingdomNationalInsuranceNumber::tryParse('§B 12 34 56 C') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `null` |
| `JG103759A` | `null` |
| `DA123456C` | `ErrorKind::Structure` |
| `AO123456C` | `ErrorKind::Structure` |
| `BG123456C` | `ErrorKind::Structure` |
| `ZZ123456C` | `ErrorKind::Structure` |
| `AB123456E` | `ErrorKind::Structure` |
| `AB12345C` | `ErrorKind::Length` |
| `AB123456A` | `null` |
| `§B 12 34 56 C` | `ErrorKind::Characters` |

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `AB12345C` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalInsuranceNumber::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `UnitedKingdomNationalInsuranceNumber::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalInsuranceNumber::compact(string $value): string` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalInsuranceNumber` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-insurance-number` for every input.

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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
