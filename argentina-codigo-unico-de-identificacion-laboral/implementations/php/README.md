# argentina-codigo-unico-de-identificacion-laboral-with-php

Validate the **Unique Labour Identification Code (CUIL)** of **Argentina** — Código Único de Identificación Laboral (CUIL) (Argentina) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust): same rules, same results.

## Introduction

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

**Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

| | |
|---|---|
| Country | Argentina, ISO 3166 code `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/argentina-codigo-unico-de-identificacion-laboral-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ArgentinaCodigoUnicoDeIdentificacionLaboral;

// A well-formed value passes.
ArgentinaCodigoUnicoDeIdentificacionLaboral::validate('20-12345678-6'); // null
ArgentinaCodigoUnicoDeIdentificacionLaboral::isValid('20-12345678-6'); // true

// A malformed value fails with the rule it broke.
ArgentinaCodigoUnicoDeIdentificacionLaboral::validate('§0-12345678-6'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ArgentinaCodigoUnicoDeIdentificacionLaboral;

$typed = '20-12345678-6';
if (ArgentinaCodigoUnicoDeIdentificacionLaboral::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ArgentinaCodigoUnicoDeIdentificacionLaboral;
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = ArgentinaCodigoUnicoDeIdentificacionLaboral::validate('§0-12345678-6');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ArgentinaCodigoUnicoDeIdentificacionLaboral;

$id = ArgentinaCodigoUnicoDeIdentificacionLaboral::parse('20-12345678-6');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 20123456786
// stored 11 characters
```

### 4. Normalize before storing

```php
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ArgentinaCodigoUnicoDeIdentificacionLaboral;

echo ArgentinaCodigoUnicoDeIdentificacionLaboral::compact('20-12345678-6'), "\n";

// Prints:
// 20123456786
```

### 5. Check many values at once

```php
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ArgentinaCodigoUnicoDeIdentificacionLaboral;

$inputs = ['20-12345678-6', '§0-12345678-6', ''];
$accepted = array_values(array_filter($inputs, ArgentinaCodigoUnicoDeIdentificacionLaboral::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ArgentinaCodigoUnicoDeIdentificacionLaboral;
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\IdentifierException;

try {
    ArgentinaCodigoUnicoDeIdentificacionLaboral::parse('§0-12345678-6');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo ArgentinaCodigoUnicoDeIdentificacionLaboral::tryParse('§0-12345678-6') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `20-12345678-6` | `null` |
| `2012345678` | `ErrorKind::Length` |
| `00123456786` | `ErrorKind::Structure` |
| `30123456786` | `ErrorKind::Checksum` |
| `§0-12345678-6` | `ErrorKind::Characters` |

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Validation rules

Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0-12345678-6` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `2012345678` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00123456786` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `30123456786` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ArgentinaCodigoUnicoDeIdentificacionLaboral::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral::compact(string $value): string` | The normalized form that is validated and stored. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `argentina-codigo-unico-de-identificacion-laboral` for every input.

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

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- [Specification](spec/index.md)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
