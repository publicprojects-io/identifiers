# lietuva-asmens-kodas-with-php

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/lietuva-asmens-kodas-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\LietuvaAsmensKodas`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\LietuvaAsmensKodas\LietuvaAsmensKodas;

// A well-formed value passes.
LietuvaAsmensKodas::validate('33309240064'); // null
LietuvaAsmensKodas::isValid('33309240064'); // true

// A malformed value fails with the rule it broke.
LietuvaAsmensKodas::validate('§3309240064'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\LietuvaAsmensKodas\LietuvaAsmensKodas;

$typed = '33309240064';
if (LietuvaAsmensKodas::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\LietuvaAsmensKodas\LietuvaAsmensKodas;
use PublicProjects\LietuvaAsmensKodas\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = LietuvaAsmensKodas::validate('§3309240064');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\LietuvaAsmensKodas\LietuvaAsmensKodas;

$id = LietuvaAsmensKodas::parse('33309240064');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 33309240064
// stored 11 characters
```

### 4. Normalize before storing

```php
use PublicProjects\LietuvaAsmensKodas\LietuvaAsmensKodas;

echo LietuvaAsmensKodas::compact('33309240064'), "\n";

// Prints:
// 33309240064
```

### 5. Check many values at once

```php
use PublicProjects\LietuvaAsmensKodas\LietuvaAsmensKodas;

$inputs = ['33309240064', '§3309240064', ''];
$accepted = array_values(array_filter($inputs, LietuvaAsmensKodas::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\LietuvaAsmensKodas\LietuvaAsmensKodas;
use PublicProjects\LietuvaAsmensKodas\IdentifierException;

try {
    LietuvaAsmensKodas::parse('§3309240064');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo LietuvaAsmensKodas::tryParse('§3309240064') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `33309240064` | `null` |
| `39001010841` | `null` |
| `39001010590` | `null` |
| `3900101000` | `ErrorKind::Length` |
| `3900101000x` | `ErrorKind::Characters` |
| `03309240064` | `ErrorKind::Structure` |
| `33319240064` | `ErrorKind::Date` |
| `13309240064` | `ErrorKind::Checksum` |
| `§3309240064` | `ErrorKind::Characters` |

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Validation rules

Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3900101000x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `3900101000` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `03309240064` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `33319240064` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `13309240064` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LietuvaAsmensKodas::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `LietuvaAsmensKodas::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `LietuvaAsmensKodas::compact(string $value): string` | The normalized form that is validated and stored. |
| `LietuvaAsmensKodas` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `lietuva-asmens-kodas` for every input.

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

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- [Specification](spec/index.md)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
