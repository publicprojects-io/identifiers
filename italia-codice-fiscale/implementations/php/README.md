# italia-codice-fiscale-with-php

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/italia-codice-fiscale-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\ItaliaCodiceFiscale`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\ItaliaCodiceFiscale\ItaliaCodiceFiscale;

// A well-formed value passes.
ItaliaCodiceFiscale::validate('RSSMRA85T10A562S'); // null
ItaliaCodiceFiscale::isValid('RSSMRA85T10A562S'); // true

// A malformed value fails with the rule it broke.
ItaliaCodiceFiscale::validate('§SSMRA85T10A562S'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\ItaliaCodiceFiscale\ItaliaCodiceFiscale;

$typed = 'RSSMRA85T10A562S';
if (ItaliaCodiceFiscale::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\ItaliaCodiceFiscale\ItaliaCodiceFiscale;
use PublicProjects\ItaliaCodiceFiscale\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = ItaliaCodiceFiscale::validate('§SSMRA85T10A562S');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\ItaliaCodiceFiscale\ItaliaCodiceFiscale;

$id = ItaliaCodiceFiscale::parse('RSSMRA85T10A562S');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// RSSMRA85T10A562S
// stored 16 characters
```

### 4. Normalize before storing

```php
use PublicProjects\ItaliaCodiceFiscale\ItaliaCodiceFiscale;

echo ItaliaCodiceFiscale::compact('RSSMRA85T10A562S'), "\n";

// Prints:
// RSSMRA85T10A562S
```

### 5. Check many values at once

```php
use PublicProjects\ItaliaCodiceFiscale\ItaliaCodiceFiscale;

$inputs = ['RSSMRA85T10A562S', '§SSMRA85T10A562S', ''];
$accepted = array_values(array_filter($inputs, ItaliaCodiceFiscale::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\ItaliaCodiceFiscale\ItaliaCodiceFiscale;
use PublicProjects\ItaliaCodiceFiscale\IdentifierException;

try {
    ItaliaCodiceFiscale::parse('§SSMRA85T10A562S');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo ItaliaCodiceFiscale::tryParse('§SSMRA85T10A562S') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `null` |
| `RSSMRA85T10A562T` | `ErrorKind::Checksum` |
| `RSSMRA85F10A562S` | `ErrorKind::Date` |
| `RSSMRA85T32A562S` | `ErrorKind::Date` |
| `1SSMRA85T10A562S` | `ErrorKind::Structure` |
| `RSSMRA85T10A562` | `ErrorKind::Length` |
| `rssmra85t10a562s` | `ErrorKind::Characters` |
| `RSSMRA62B25E205I` | `null` |
| `RSSMRA62B25E205Y` | `ErrorKind::Checksum` |
| `RSSMRA85T50A562W` | `null` |
| `RSSMRA85T10A56NH` | `null` |
| `RSSMRA85G10A562S` | `ErrorKind::Date` |
| `RSSMRA85B70A562S` | `ErrorKind::Date` |
| `RSSMRA85T101562S` | `ErrorKind::Structure` |
| `§SSMRA85T10A562S` | `ErrorKind::Characters` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ItaliaCodiceFiscale::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `ItaliaCodiceFiscale::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `ItaliaCodiceFiscale::compact(string $value): string` | The normalized form that is validated and stored. |
| `ItaliaCodiceFiscale` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
