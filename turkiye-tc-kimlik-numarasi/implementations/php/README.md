# turkiye-tc-kimlik-numarasi-with-php

Validate the **Turkish Republic Identity Number** of **Turkey** — T.C. Kimlik Numarası (Türkiye) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`turkiye-tc-kimlik-numarasi`](https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

| | |
|---|---|
| Country | Turkey (Türkiye), ISO 3166 code `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/turkiye-tc-kimlik-numarasi-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\TurkiyeTcKimlikNumarasi`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\TurkiyeTcKimlikNumarasi\TurkiyeTcKimlikNumarasi;

// A well-formed value passes.
TurkiyeTcKimlikNumarasi::validate('10000000146'); // null
TurkiyeTcKimlikNumarasi::isValid('10000000146'); // true

// A malformed value fails with the rule it broke.
TurkiyeTcKimlikNumarasi::validate('§0000000146'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\TurkiyeTcKimlikNumarasi\TurkiyeTcKimlikNumarasi;

$typed = '10000000146';
if (TurkiyeTcKimlikNumarasi::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\TurkiyeTcKimlikNumarasi\TurkiyeTcKimlikNumarasi;
use PublicProjects\TurkiyeTcKimlikNumarasi\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = TurkiyeTcKimlikNumarasi::validate('§0000000146');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\TurkiyeTcKimlikNumarasi\TurkiyeTcKimlikNumarasi;

$id = TurkiyeTcKimlikNumarasi::parse('10000000146');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 10000000146
// stored 11 characters
```

### 4. Normalize before storing

```php
use PublicProjects\TurkiyeTcKimlikNumarasi\TurkiyeTcKimlikNumarasi;

echo TurkiyeTcKimlikNumarasi::compact('10000000146'), "\n";

// Prints:
// 10000000146
```

### 5. Check many values at once

```php
use PublicProjects\TurkiyeTcKimlikNumarasi\TurkiyeTcKimlikNumarasi;

$inputs = ['10000000146', '§0000000146', ''];
$accepted = array_values(array_filter($inputs, TurkiyeTcKimlikNumarasi::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\TurkiyeTcKimlikNumarasi\TurkiyeTcKimlikNumarasi;
use PublicProjects\TurkiyeTcKimlikNumarasi\IdentifierException;

try {
    TurkiyeTcKimlikNumarasi::parse('§0000000146');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo TurkiyeTcKimlikNumarasi::tryParse('§0000000146') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10000000146` | `null` |
| `1234567890` | `ErrorKind::Length` |
| `1234567890x` | `ErrorKind::Characters` |
| `00000000146` | `ErrorKind::Structure` |
| `20000000146` | `ErrorKind::Checksum` |
| `§0000000146` | `ErrorKind::Characters` |

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Validation rules

Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `1234567890x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `1234567890` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00000000146` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `20000000146` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `TurkiyeTcKimlikNumarasi::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `TurkiyeTcKimlikNumarasi::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `TurkiyeTcKimlikNumarasi::compact(string $value): string` | The normalized form that is validated and stored. |
| `TurkiyeTcKimlikNumarasi` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `turkiye-tc-kimlik-numarasi` for every input.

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

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
