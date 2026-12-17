# liechtenstein-national-identity-card-number-with-php

Validate the **National Identity Card Number** of **Liechtenstein** — Identitätskarten-Nummer (Liechtenstein) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`liechtenstein-national-identity-card-number`](https://github.com/publicprojects-io/liechtenstein-national-identity-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

**Where to find it:** Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

| | |
|---|---|
| Country | Liechtenstein, ISO 3166 code `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/liechtenstein-national-identity-card-number-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\LiechtensteinNationalIdentityCardNumber`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\LiechtensteinNationalIdentityCardNumber\LiechtensteinNationalIdentityCardNumber;

// A well-formed value passes.
LiechtensteinNationalIdentityCardNumber::validate('ID022143586'); // null
LiechtensteinNationalIdentityCardNumber::isValid('ID022143586'); // true

// A malformed value fails with the rule it broke.
LiechtensteinNationalIdentityCardNumber::validate('§D022143586'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\LiechtensteinNationalIdentityCardNumber\LiechtensteinNationalIdentityCardNumber;

$typed = 'ID022143586';
if (LiechtensteinNationalIdentityCardNumber::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\LiechtensteinNationalIdentityCardNumber\LiechtensteinNationalIdentityCardNumber;
use PublicProjects\LiechtensteinNationalIdentityCardNumber\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = LiechtensteinNationalIdentityCardNumber::validate('§D022143586');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\LiechtensteinNationalIdentityCardNumber\LiechtensteinNationalIdentityCardNumber;

$id = LiechtensteinNationalIdentityCardNumber::parse('ID022143586');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// ID022143586
// stored 11 characters
```

### 4. Normalize before storing

```php
use PublicProjects\LiechtensteinNationalIdentityCardNumber\LiechtensteinNationalIdentityCardNumber;

echo LiechtensteinNationalIdentityCardNumber::compact('ID022143586'), "\n";

// Prints:
// ID022143586
```

### 5. Check many values at once

```php
use PublicProjects\LiechtensteinNationalIdentityCardNumber\LiechtensteinNationalIdentityCardNumber;

$inputs = ['ID022143586', '§D022143586', ''];
$accepted = array_values(array_filter($inputs, LiechtensteinNationalIdentityCardNumber::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\LiechtensteinNationalIdentityCardNumber\LiechtensteinNationalIdentityCardNumber;
use PublicProjects\LiechtensteinNationalIdentityCardNumber\IdentifierException;

try {
    LiechtensteinNationalIdentityCardNumber::parse('§D022143586');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo LiechtensteinNationalIdentityCardNumber::tryParse('§D022143586') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ID022143586` | `null` |
| `ID0221435860` | `ErrorKind::Length` |
| `0D022143586` | `ErrorKind::Structure` |
| `§D022143586` | `ErrorKind::Characters` |

## Format

2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

## Validation rules

Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§D022143586` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `ID0221435860` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0D022143586` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LiechtensteinNationalIdentityCardNumber::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `LiechtensteinNationalIdentityCardNumber::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `LiechtensteinNationalIdentityCardNumber::compact(string $value): string` | The normalized form that is validated and stored. |
| `LiechtensteinNationalIdentityCardNumber` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `liechtenstein-national-identity-card-number` for every input.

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

- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)
- [Specification](spec/index.md)
- Lily Design System `liechtenstein-national-identity-card-number-input` and `liechtenstein-national-identity-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
