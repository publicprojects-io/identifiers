# iran-kod-e-melli-with-php

Validate the **National Code** of **Iran** — کد ملی (Kod-e Melli) (ایران (Īrān)) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`iran-kod-e-melli`](https://github.com/publicprojects-io/iran-kod-e-melli/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

**Where to find it:** Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

| | |
|---|---|
| Country | Iran (ایران (Īrān)), ISO 3166 code `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/iran-kod-e-melli-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\IranKodEMelli`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\IranKodEMelli\IranKodEMelli;

// A well-formed value passes.
IranKodEMelli::validate('0499370899'); // null
IranKodEMelli::isValid('0499370899'); // true

// A malformed value fails with the rule it broke.
IranKodEMelli::validate('§499370899'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\IranKodEMelli\IranKodEMelli;

$typed = '0499370899';
if (IranKodEMelli::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\IranKodEMelli\IranKodEMelli;
use PublicProjects\IranKodEMelli\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = IranKodEMelli::validate('§499370899');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\IranKodEMelli\IranKodEMelli;

$id = IranKodEMelli::parse('0499370899');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 0499370899
// stored 10 characters
```

### 4. Normalize before storing

```php
use PublicProjects\IranKodEMelli\IranKodEMelli;

echo IranKodEMelli::compact('0499370899'), "\n";

// Prints:
// 0499370899
```

### 5. Check many values at once

```php
use PublicProjects\IranKodEMelli\IranKodEMelli;

$inputs = ['0499370899', '§499370899', ''];
$accepted = array_values(array_filter($inputs, IranKodEMelli::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\IranKodEMelli\IranKodEMelli;
use PublicProjects\IranKodEMelli\IdentifierException;

try {
    IranKodEMelli::parse('§499370899');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo IranKodEMelli::tryParse('§499370899') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `0499370899` | `null` |
| `0499370898` | `ErrorKind::Checksum` |
| `1111111111` | `ErrorKind::Structure` |
| `049937089` | `ErrorKind::Length` |
| `049937089x` | `ErrorKind::Characters` |
| `0499370090` | `null` |
| `0499370041` | `null` |
| `0499370890` | `ErrorKind::Checksum` |
| `§499370899` | `ErrorKind::Characters` |

## Format

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Validation rules

Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `049937089x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `049937089` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1111111111` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0499370898` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `IranKodEMelli::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `IranKodEMelli::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `IranKodEMelli::compact(string $value): string` | The normalized form that is validated and stored. |
| `IranKodEMelli` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `iran-kod-e-melli` for every input.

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

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
