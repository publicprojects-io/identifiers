# australia-individual-healthcare-identifier-with-php

Validate the **Individual Healthcare Identifier (IHI)** of **Australia** in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`australia-individual-healthcare-identifier`](https://github.com/publicprojects-io/australia-individual-healthcare-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

**Where to find it:** Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

| | |
|---|---|
| Country | Australia, ISO 3166 code `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/australia-individual-healthcare-identifier-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\AustraliaIndividualHealthcareIdentifier`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\AustraliaIndividualHealthcareIdentifier\AustraliaIndividualHealthcareIdentifier;

// A well-formed value passes.
AustraliaIndividualHealthcareIdentifier::validate('8003 6087 6543 2109'); // null
AustraliaIndividualHealthcareIdentifier::isValid('8003 6087 6543 2109'); // true

// A malformed value fails with the rule it broke.
AustraliaIndividualHealthcareIdentifier::validate('§003 6087 6543 2109'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\AustraliaIndividualHealthcareIdentifier\AustraliaIndividualHealthcareIdentifier;

$typed = '8003 6087 6543 2109';
if (AustraliaIndividualHealthcareIdentifier::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\AustraliaIndividualHealthcareIdentifier\AustraliaIndividualHealthcareIdentifier;
use PublicProjects\AustraliaIndividualHealthcareIdentifier\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = AustraliaIndividualHealthcareIdentifier::validate('§003 6087 6543 2109');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\AustraliaIndividualHealthcareIdentifier\AustraliaIndividualHealthcareIdentifier;

$id = AustraliaIndividualHealthcareIdentifier::parse('8003 6087 6543 2109');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 8003608765432109
// stored 16 characters
```

### 4. Normalize before storing

```php
use PublicProjects\AustraliaIndividualHealthcareIdentifier\AustraliaIndividualHealthcareIdentifier;

echo AustraliaIndividualHealthcareIdentifier::compact('8003 6087 6543 2109'), "\n";

// Prints:
// 8003608765432109
```

### 5. Check many values at once

```php
use PublicProjects\AustraliaIndividualHealthcareIdentifier\AustraliaIndividualHealthcareIdentifier;

$inputs = ['8003 6087 6543 2109', '§003 6087 6543 2109', ''];
$accepted = array_values(array_filter($inputs, AustraliaIndividualHealthcareIdentifier::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\AustraliaIndividualHealthcareIdentifier\AustraliaIndividualHealthcareIdentifier;
use PublicProjects\AustraliaIndividualHealthcareIdentifier\IdentifierException;

try {
    AustraliaIndividualHealthcareIdentifier::parse('§003 6087 6543 2109');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo AustraliaIndividualHealthcareIdentifier::tryParse('§003 6087 6543 2109') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8003 6087 6543 2109` | `null` |
| `800360876543210` | `ErrorKind::Length` |
| `0003608765432109` | `ErrorKind::Structure` |
| `8003600765432109` | `ErrorKind::Checksum` |
| `§003 6087 6543 2109` | `ErrorKind::Characters` |

## Format

16 digits assigned by the Healthcare Identifiers Service.

## Validation rules

Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§003 6087 6543 2109` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `800360876543210` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0003608765432109` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8003600765432109` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AustraliaIndividualHealthcareIdentifier::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `AustraliaIndividualHealthcareIdentifier::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `AustraliaIndividualHealthcareIdentifier::compact(string $value): string` | The normalized form that is validated and stored. |
| `AustraliaIndividualHealthcareIdentifier` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `australia-individual-healthcare-identifier` for every input.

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

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- [Specification](spec/index.md)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
