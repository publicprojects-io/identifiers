# sverige-personnummer-with-php

Validate the **Personal Identity Number** of **Sweden** — Personnummer (Sverige) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

**Where to find it:** Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

| | |
|---|---|
| Country | Sweden (Sverige), ISO 3166 code `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/sverige-personnummer-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\SverigePersonnummer`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\SverigePersonnummer\SverigePersonnummer;

// A well-formed value passes.
SverigePersonnummer::validate('811218-9876'); // null
SverigePersonnummer::isValid('811218-9876'); // true

// A malformed value fails with the rule it broke.
SverigePersonnummer::validate('§11218-9876'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\SverigePersonnummer\SverigePersonnummer;

$typed = '811218-9876';
if (SverigePersonnummer::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\SverigePersonnummer\SverigePersonnummer;
use PublicProjects\SverigePersonnummer\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = SverigePersonnummer::validate('§11218-9876');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\SverigePersonnummer\SverigePersonnummer;

$id = SverigePersonnummer::parse('811218-9876');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 8112189876
// stored 10 characters
```

### 4. Normalize before storing

```php
use PublicProjects\SverigePersonnummer\SverigePersonnummer;

echo SverigePersonnummer::compact('811218-9876'), "\n";

// Prints:
// 8112189876
```

### 5. Check many values at once

```php
use PublicProjects\SverigePersonnummer\SverigePersonnummer;

$inputs = ['811218-9876', '§11218-9876', ''];
$accepted = array_values(array_filter($inputs, SverigePersonnummer::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\SverigePersonnummer\SverigePersonnummer;
use PublicProjects\SverigePersonnummer\IdentifierException;

try {
    SverigePersonnummer::parse('§11218-9876');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo SverigePersonnummer::tryParse('§11218-9876') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `811218-9876` | `null` |
| `811228-9874` | `null` |
| `19811228-9874` | `null` |
| `198112289874` | `null` |
| `198102909874` | `ErrorKind::Date` |
| `811228-9875` | `ErrorKind::Checksum` |
| `19810230-9874` | `ErrorKind::Date` |
| `811228-987` | `ErrorKind::Length` |
| `81122x-9874` | `ErrorKind::Characters` |
| `811218+9876` | `null` |
| `811278-9873` | `null` |
| `20000229-2399` | `null` |
| `19000229-2399` | `ErrorKind::Date` |
| `19811218-9877` | `ErrorKind::Checksum` |
| `§11218-9876` | `ErrorKind::Characters` |

## Format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Validation rules

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `81122x-9874` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `811228-987` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `198102909874` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `811228-9875` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SverigePersonnummer::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `SverigePersonnummer::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `SverigePersonnummer::compact(string $value): string` | The normalized form that is validated and stored. |
| `SverigePersonnummer` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `sverige-personnummer` for every input.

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

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- [Specification](spec/index.md)
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
