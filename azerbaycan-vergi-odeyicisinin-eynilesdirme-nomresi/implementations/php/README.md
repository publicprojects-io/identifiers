# azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-php

Validate the **Taxpayer Identification Number (VOEN)** of **Azerbaijan** — Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) (Azərbaycan) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`](https://github.com/publicprojects-io/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

**Where to find it:** Printed on the taxpayer registration certificate and on invoices, and searchable in the State Tax Service taxpayer register.

| | |
|---|---|
| Country | Azerbaijan (Azərbaycan), ISO 3166 code `AZ` |
| Identifier | Taxpayer Identification Number (VOEN) |
| Native name | Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi;

// A well-formed value passes.
AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate('1400057421'); // null
AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::isValid('1400057421'); // true

// A malformed value fails with the rule it broke.
AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate('§400057421'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi;

$typed = '1400057421';
if (AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi;
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate('§400057421');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi;

$id = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::parse('1400057421');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 1400057421
// stored 10 characters
```

### 4. Normalize before storing

```php
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi;

echo AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact('1400057421'), "\n";

// Prints:
// 1400057421
```

### 5. Check many values at once

```php
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi;

$inputs = ['1400057421', '§400057421', ''];
$accepted = array_values(array_filter($inputs, AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi;
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\IdentifierException;

try {
    AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::parse('§400057421');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::tryParse('§400057421') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1400057421` | `null` |
| `140005742` | `ErrorKind::Length` |
| `1400057423` | `ErrorKind::Structure` |
| `1525855852` | `null` |
| `§400057421` | `ErrorKind::Characters` |

## Format

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

## Validation rules

Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§400057421` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `140005742` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1400057423` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact(string $value): string` | The normalized form that is validated and stored. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-input` and `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
