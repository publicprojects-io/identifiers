# belgique-numero-de-registre-national-with-php

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/belgique-numero-de-registre-national-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\BelgiqueNumeroDeRegistreNational`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\BelgiqueNumeroDeRegistreNational\BelgiqueNumeroDeRegistreNational;

// A well-formed value passes.
BelgiqueNumeroDeRegistreNational::validate('85.07.30-033.28'); // null
BelgiqueNumeroDeRegistreNational::isValid('85.07.30-033.28'); // true

// A malformed value fails with the rule it broke.
BelgiqueNumeroDeRegistreNational::validate('§5.07.30-033.28'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\BelgiqueNumeroDeRegistreNational\BelgiqueNumeroDeRegistreNational;

$typed = '85.07.30-033.28';
if (BelgiqueNumeroDeRegistreNational::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\BelgiqueNumeroDeRegistreNational\BelgiqueNumeroDeRegistreNational;
use PublicProjects\BelgiqueNumeroDeRegistreNational\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = BelgiqueNumeroDeRegistreNational::validate('§5.07.30-033.28');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\BelgiqueNumeroDeRegistreNational\BelgiqueNumeroDeRegistreNational;

$id = BelgiqueNumeroDeRegistreNational::parse('85.07.30-033.28');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 85073003328
// stored 11 characters
```

### 4. Normalize before storing

```php
use PublicProjects\BelgiqueNumeroDeRegistreNational\BelgiqueNumeroDeRegistreNational;

echo BelgiqueNumeroDeRegistreNational::compact('85.07.30-033.28'), "\n";

// Prints:
// 85073003328
```

### 5. Check many values at once

```php
use PublicProjects\BelgiqueNumeroDeRegistreNational\BelgiqueNumeroDeRegistreNational;

$inputs = ['85.07.30-033.28', '§5.07.30-033.28', ''];
$accepted = array_values(array_filter($inputs, BelgiqueNumeroDeRegistreNational::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\BelgiqueNumeroDeRegistreNational\BelgiqueNumeroDeRegistreNational;
use PublicProjects\BelgiqueNumeroDeRegistreNational\IdentifierException;

try {
    BelgiqueNumeroDeRegistreNational::parse('§5.07.30-033.28');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo BelgiqueNumeroDeRegistreNational::tryParse('§5.07.30-033.28') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `null` |
| `85.07.30-033.29` | `ErrorKind::Checksum` |
| `85.19.30-033.28` | `ErrorKind::Date` |
| `85.07.32-033.28` | `ErrorKind::Date` |
| `85.07.30-000.28` | `ErrorKind::Structure` |
| `85.07.30-033.2` | `ErrorKind::Length` |
| `85.07.30-033.2x` | `ErrorKind::Characters` |
| `20.01.01-001.37` | `null` |
| `00.01.01-001.05` | `null` |
| `85.27.30-033.71` | `null` |
| `85.47.30-033.17` | `null` |
| `85.00.00-001.38` | `null` |
| `85.13.01-001.00` | `ErrorKind::Date` |
| `85.07.30-000.61` | `ErrorKind::Structure` |
| `§5.07.30-033.28` | `ErrorKind::Characters` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BelgiqueNumeroDeRegistreNational::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `BelgiqueNumeroDeRegistreNational::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `BelgiqueNumeroDeRegistreNational::compact(string $value): string` | The normalized form that is validated and stored. |
| `BelgiqueNumeroDeRegistreNational` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
