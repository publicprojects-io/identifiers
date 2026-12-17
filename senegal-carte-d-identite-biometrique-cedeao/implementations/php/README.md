# senegal-carte-d-identite-biometrique-cedeao-with-php

Validate the **ECOWAS Biometric Identity Card Number** of **Senegal** — Numéro de la carte d'identité biométrique CEDEAO (Sénégal) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`senegal-carte-d-identite-biometrique-cedeao`](https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/rust): same rules, same results.

## Introduction

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Where to find it:** Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\SenegalCarteDIdentiteBiometriqueCedeao;

// A well-formed value passes.
SenegalCarteDIdentiteBiometriqueCedeao::validate('1 01 19800115 12345 6'); // null
SenegalCarteDIdentiteBiometriqueCedeao::isValid('1 01 19800115 12345 6'); // true

// A malformed value fails with the rule it broke.
SenegalCarteDIdentiteBiometriqueCedeao::validate('§ 01 19800115 12345 6'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\SenegalCarteDIdentiteBiometriqueCedeao;

$typed = '1 01 19800115 12345 6';
if (SenegalCarteDIdentiteBiometriqueCedeao::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\SenegalCarteDIdentiteBiometriqueCedeao;
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = SenegalCarteDIdentiteBiometriqueCedeao::validate('§ 01 19800115 12345 6');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\SenegalCarteDIdentiteBiometriqueCedeao;

$id = SenegalCarteDIdentiteBiometriqueCedeao::parse('1 01 19800115 12345 6');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 10119800115123456
// stored 17 characters
```

### 4. Normalize before storing

```php
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\SenegalCarteDIdentiteBiometriqueCedeao;

echo SenegalCarteDIdentiteBiometriqueCedeao::compact('1 01 19800115 12345 6'), "\n";

// Prints:
// 10119800115123456
```

### 5. Check many values at once

```php
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\SenegalCarteDIdentiteBiometriqueCedeao;

$inputs = ['1 01 19800115 12345 6', '§ 01 19800115 12345 6', ''];
$accepted = array_values(array_filter($inputs, SenegalCarteDIdentiteBiometriqueCedeao::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\SenegalCarteDIdentiteBiometriqueCedeao;
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\IdentifierException;

try {
    SenegalCarteDIdentiteBiometriqueCedeao::parse('§ 01 19800115 12345 6');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo SenegalCarteDIdentiteBiometriqueCedeao::tryParse('§ 01 19800115 12345 6') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `null` |
| `1011980011512345` | `ErrorKind::Length` |
| `30119800115123456` | `ErrorKind::Structure` |
| `10119800230123456` | `ErrorKind::Date` |
| `21420000229000011` | `null` |
| `§ 01 19800115 12345 6` | `ErrorKind::Characters` |

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Validation rules

Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 01 19800115 12345 6` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `1011980011512345` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `30119800115123456` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `10119800230123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SenegalCarteDIdentiteBiometriqueCedeao::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `SenegalCarteDIdentiteBiometriqueCedeao::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `SenegalCarteDIdentiteBiometriqueCedeao::compact(string $value): string` | The normalized form that is validated and stored. |
| `SenegalCarteDIdentiteBiometriqueCedeao` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `senegal-carte-d-identite-biometrique-cedeao` for every input.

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
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
