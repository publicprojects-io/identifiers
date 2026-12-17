# portugal-numero-de-identificacao-fiscal-with-php

Validate the **Tax Identification Number (NIF)** of **Portugal** — Número de Identificação Fiscal (NIF) (Portugal) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`portugal-numero-de-identificacao-fiscal`](https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

**Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

| | |
|---|---|
| Country | Portugal, ISO 3166 code `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/portugal-numero-de-identificacao-fiscal-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\PortugalNumeroDeIdentificacaoFiscal`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\PortugalNumeroDeIdentificacaoFiscal;

// A well-formed value passes.
PortugalNumeroDeIdentificacaoFiscal::validate('123456789'); // null
PortugalNumeroDeIdentificacaoFiscal::isValid('123456789'); // true

// A malformed value fails with the rule it broke.
PortugalNumeroDeIdentificacaoFiscal::validate('§23456789'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\PortugalNumeroDeIdentificacaoFiscal;

$typed = '123456789';
if (PortugalNumeroDeIdentificacaoFiscal::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\PortugalNumeroDeIdentificacaoFiscal;
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = PortugalNumeroDeIdentificacaoFiscal::validate('§23456789');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\PortugalNumeroDeIdentificacaoFiscal;

$id = PortugalNumeroDeIdentificacaoFiscal::parse('123456789');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 123456789
// stored 9 characters
```

### 4. Normalize before storing

```php
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\PortugalNumeroDeIdentificacaoFiscal;

echo PortugalNumeroDeIdentificacaoFiscal::compact('123456789'), "\n";

// Prints:
// 123456789
```

### 5. Check many values at once

```php
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\PortugalNumeroDeIdentificacaoFiscal;

$inputs = ['123456789', '§23456789', ''];
$accepted = array_values(array_filter($inputs, PortugalNumeroDeIdentificacaoFiscal::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\PortugalNumeroDeIdentificacaoFiscal;
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\IdentifierException;

try {
    PortugalNumeroDeIdentificacaoFiscal::parse('§23456789');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo PortugalNumeroDeIdentificacaoFiscal::tryParse('§23456789') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123456789` | `null` |
| `123456788` | `ErrorKind::Checksum` |
| `12345678` | `ErrorKind::Length` |
| `12345678x` | `ErrorKind::Characters` |
| `200000080` | `null` |
| `200000020` | `null` |
| `123456780` | `ErrorKind::Checksum` |
| `§23456789` | `ErrorKind::Characters` |

## Format

9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

## Validation rules

Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `12345678` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456788` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PortugalNumeroDeIdentificacaoFiscal::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `PortugalNumeroDeIdentificacaoFiscal::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `PortugalNumeroDeIdentificacaoFiscal::compact(string $value): string` | The normalized form that is validated and stored. |
| `PortugalNumeroDeIdentificacaoFiscal` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `portugal-numero-de-identificacao-fiscal` for every input.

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

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- [Specification](spec/index.md)
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
