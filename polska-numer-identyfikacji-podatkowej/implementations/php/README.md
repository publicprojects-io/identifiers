# polska-numer-identyfikacji-podatkowej-with-php

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`polska-numer-identyfikacji-podatkowej`](https://github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/polska-numer-identyfikacji-podatkowej-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\PolskaNumerIdentyfikacjiPodatkowej`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\PolskaNumerIdentyfikacjiPodatkowej;

// A well-formed value passes.
PolskaNumerIdentyfikacjiPodatkowej::validate('123-456-32-18'); // null
PolskaNumerIdentyfikacjiPodatkowej::isValid('123-456-32-18'); // true

// A malformed value fails with the rule it broke.
PolskaNumerIdentyfikacjiPodatkowej::validate('§23-456-32-18'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\PolskaNumerIdentyfikacjiPodatkowej;

$typed = '123-456-32-18';
if (PolskaNumerIdentyfikacjiPodatkowej::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\PolskaNumerIdentyfikacjiPodatkowej;
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = PolskaNumerIdentyfikacjiPodatkowej::validate('§23-456-32-18');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\PolskaNumerIdentyfikacjiPodatkowej;

$id = PolskaNumerIdentyfikacjiPodatkowej::parse('123-456-32-18');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 1234563218
// stored 10 characters
```

### 4. Normalize before storing

```php
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\PolskaNumerIdentyfikacjiPodatkowej;

echo PolskaNumerIdentyfikacjiPodatkowej::compact('123-456-32-18'), "\n";

// Prints:
// 1234563218
```

### 5. Check many values at once

```php
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\PolskaNumerIdentyfikacjiPodatkowej;

$inputs = ['123-456-32-18', '§23-456-32-18', ''];
$accepted = array_values(array_filter($inputs, PolskaNumerIdentyfikacjiPodatkowej::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\PolskaNumerIdentyfikacjiPodatkowej;
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\IdentifierException;

try {
    PolskaNumerIdentyfikacjiPodatkowej::parse('§23-456-32-18');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo PolskaNumerIdentyfikacjiPodatkowej::tryParse('§23-456-32-18') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-456-32-18` | `null` |
| `526-025-02-74` | `null` |
| `526-025-02` | `ErrorKind::Length` |
| `0234563218` | `ErrorKind::Checksum` |
| `§23-456-32-18` | `ErrorKind::Characters` |

## Format

10 numeric digits used for tax identification.

## Validation rules

Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§23-456-32-18` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `526-025-02` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0234563218` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PolskaNumerIdentyfikacjiPodatkowej::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `PolskaNumerIdentyfikacjiPodatkowej::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `PolskaNumerIdentyfikacjiPodatkowej::compact(string $value): string` | The normalized form that is validated and stored. |
| `PolskaNumerIdentyfikacjiPodatkowej` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `polska-numer-identyfikacji-podatkowej` for every input.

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

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- [Specification](spec/index.md)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
