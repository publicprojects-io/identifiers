# nederland-burgerservice-nummer-with-php

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`nederland-burgerservice-nummer`](https://github.com/publicprojects-io/nederland-burgerservice-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/nederland-burgerservice-nummer-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\NederlandBurgerserviceNummer`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\NederlandBurgerserviceNummer\NederlandBurgerserviceNummer;

// A well-formed value passes.
NederlandBurgerserviceNummer::validate('111222333'); // null
NederlandBurgerserviceNummer::isValid('111222333'); // true

// A malformed value fails with the rule it broke.
NederlandBurgerserviceNummer::validate('§11222333'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\NederlandBurgerserviceNummer\NederlandBurgerserviceNummer;

$typed = '111222333';
if (NederlandBurgerserviceNummer::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\NederlandBurgerserviceNummer\NederlandBurgerserviceNummer;
use PublicProjects\NederlandBurgerserviceNummer\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = NederlandBurgerserviceNummer::validate('§11222333');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\NederlandBurgerserviceNummer\NederlandBurgerserviceNummer;

$id = NederlandBurgerserviceNummer::parse('111222333');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 111222333
// stored 9 characters
```

### 4. Normalize before storing

```php
use PublicProjects\NederlandBurgerserviceNummer\NederlandBurgerserviceNummer;

echo NederlandBurgerserviceNummer::compact('111222333'), "\n";

// Prints:
// 111222333
```

### 5. Check many values at once

```php
use PublicProjects\NederlandBurgerserviceNummer\NederlandBurgerserviceNummer;

$inputs = ['111222333', '§11222333', ''];
$accepted = array_values(array_filter($inputs, NederlandBurgerserviceNummer::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\NederlandBurgerserviceNummer\NederlandBurgerserviceNummer;
use PublicProjects\NederlandBurgerserviceNummer\IdentifierException;

try {
    NederlandBurgerserviceNummer::parse('§11222333');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo NederlandBurgerserviceNummer::tryParse('§11222333') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111222333` | `null` |
| `111222334` | `ErrorKind::Checksum` |
| `000000000` | `ErrorKind::Checksum` |
| `11122233` | `ErrorKind::Length` |
| `11122233a` | `ErrorKind::Characters` |
| `§11222333` | `ErrorKind::Characters` |

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Validation rules

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11122233a` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `11122233` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `111222334` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NederlandBurgerserviceNummer::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `NederlandBurgerserviceNummer::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `NederlandBurgerserviceNummer::compact(string $value): string` | The normalized form that is validated and stored. |
| `NederlandBurgerserviceNummer` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `nederland-burgerservice-nummer` for every input.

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

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- [Specification](spec/index.md)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
