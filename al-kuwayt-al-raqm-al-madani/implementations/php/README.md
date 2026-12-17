# al-kuwayt-al-raqm-al-madani-with-php

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`al-kuwayt-al-raqm-al-madani`](https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/al-kuwayt-al-raqm-al-madani-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\AlKuwaytAlRaqmAlMadani`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\AlKuwaytAlRaqmAlMadani\AlKuwaytAlRaqmAlMadani;

// A well-formed value passes.
AlKuwaytAlRaqmAlMadani::validate('290011501239'); // null
AlKuwaytAlRaqmAlMadani::isValid('290011501239'); // true

// A malformed value fails with the rule it broke.
AlKuwaytAlRaqmAlMadani::validate('§90011501239'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\AlKuwaytAlRaqmAlMadani\AlKuwaytAlRaqmAlMadani;

$typed = '290011501239';
if (AlKuwaytAlRaqmAlMadani::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\AlKuwaytAlRaqmAlMadani\AlKuwaytAlRaqmAlMadani;
use PublicProjects\AlKuwaytAlRaqmAlMadani\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = AlKuwaytAlRaqmAlMadani::validate('§90011501239');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\AlKuwaytAlRaqmAlMadani\AlKuwaytAlRaqmAlMadani;

$id = AlKuwaytAlRaqmAlMadani::parse('290011501239');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 290011501239
// stored 12 characters
```

### 4. Normalize before storing

```php
use PublicProjects\AlKuwaytAlRaqmAlMadani\AlKuwaytAlRaqmAlMadani;

echo AlKuwaytAlRaqmAlMadani::compact('290011501239'), "\n";

// Prints:
// 290011501239
```

### 5. Check many values at once

```php
use PublicProjects\AlKuwaytAlRaqmAlMadani\AlKuwaytAlRaqmAlMadani;

$inputs = ['290011501239', '§90011501239', ''];
$accepted = array_values(array_filter($inputs, AlKuwaytAlRaqmAlMadani::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\AlKuwaytAlRaqmAlMadani\AlKuwaytAlRaqmAlMadani;
use PublicProjects\AlKuwaytAlRaqmAlMadani\IdentifierException;

try {
    AlKuwaytAlRaqmAlMadani::parse('§90011501239');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo AlKuwaytAlRaqmAlMadani::tryParse('§90011501239') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `290011501239` | `null` |
| `29001150123` | `ErrorKind::Length` |
| `190011501239` | `ErrorKind::Structure` |
| `290013501239` | `ErrorKind::Date` |
| `290011501238` | `ErrorKind::Checksum` |
| `290011501247` | `null` |
| `000000000027` | `ErrorKind::Structure` |
| `§90011501239` | `ErrorKind::Characters` |

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Validation rules

Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§90011501239` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `29001150123` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `190011501239` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `290013501239` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `290011501238` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AlKuwaytAlRaqmAlMadani::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `AlKuwaytAlRaqmAlMadani::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `AlKuwaytAlRaqmAlMadani::compact(string $value): string` | The normalized form that is validated and stored. |
| `AlKuwaytAlRaqmAlMadani` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `al-kuwayt-al-raqm-al-madani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
