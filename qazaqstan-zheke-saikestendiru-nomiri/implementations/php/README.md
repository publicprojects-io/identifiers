# qazaqstan-zheke-saikestendiru-nomiri-with-php

Validate the **Individual Identification Number (IIN)** of **Kazakhstan** — Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) (Қазақстан (Qazaqstan)) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`qazaqstan-zheke-saikestendiru-nomiri`](https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

**Where to find it:** Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)), ISO 3166 code `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/qazaqstan-zheke-saikestendiru-nomiri-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\QazaqstanZhekeSaikestendiruNomiri`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\QazaqstanZhekeSaikestendiruNomiri;

// A well-formed value passes.
QazaqstanZhekeSaikestendiruNomiri::validate('950101300016'); // null
QazaqstanZhekeSaikestendiruNomiri::isValid('950101300016'); // true

// A malformed value fails with the rule it broke.
QazaqstanZhekeSaikestendiruNomiri::validate('§50101300016'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\QazaqstanZhekeSaikestendiruNomiri;

$typed = '950101300016';
if (QazaqstanZhekeSaikestendiruNomiri::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\QazaqstanZhekeSaikestendiruNomiri;
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = QazaqstanZhekeSaikestendiruNomiri::validate('§50101300016');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\QazaqstanZhekeSaikestendiruNomiri;

$id = QazaqstanZhekeSaikestendiruNomiri::parse('950101300016');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 950101300016
// stored 12 characters
```

### 4. Normalize before storing

```php
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\QazaqstanZhekeSaikestendiruNomiri;

echo QazaqstanZhekeSaikestendiruNomiri::compact('950101300016'), "\n";

// Prints:
// 950101300016
```

### 5. Check many values at once

```php
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\QazaqstanZhekeSaikestendiruNomiri;

$inputs = ['950101300016', '§50101300016', ''];
$accepted = array_values(array_filter($inputs, QazaqstanZhekeSaikestendiruNomiri::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\QazaqstanZhekeSaikestendiruNomiri;
use PublicProjects\QazaqstanZhekeSaikestendiruNomiri\IdentifierException;

try {
    QazaqstanZhekeSaikestendiruNomiri::parse('§50101300016');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo QazaqstanZhekeSaikestendiruNomiri::tryParse('§50101300016') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `950101300016` | `null` |
| `850101701234` | `ErrorKind::Structure` |
| `851301501234` | `ErrorKind::Date` |
| `8501015012` | `ErrorKind::Length` |
| `050101300016` | `ErrorKind::Checksum` |
| `§50101300016` | `ErrorKind::Characters` |

## Format

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Validation rules

Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§50101300016` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `8501015012` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `850101701234` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `851301501234` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `050101300016` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `QazaqstanZhekeSaikestendiruNomiri::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `QazaqstanZhekeSaikestendiruNomiri::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `QazaqstanZhekeSaikestendiruNomiri::compact(string $value): string` | The normalized form that is validated and stored. |
| `QazaqstanZhekeSaikestendiruNomiri` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `qazaqstan-zheke-saikestendiru-nomiri` for every input.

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

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- [Specification](spec/index.md)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
