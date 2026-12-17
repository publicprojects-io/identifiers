# mongol-registriin-dugaar-with-php

Validate the **Civil Registration Number** of **Mongolia** — Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Where to find it:** Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
composer require publicprojects/mongol-registriin-dugaar-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\MongolRegistriinDugaar`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\MongolRegistriinDugaar\MongolRegistriinDugaar;

// A well-formed value passes.
MongolRegistriinDugaar::validate('УБ90010112'); // null
MongolRegistriinDugaar::isValid('УБ90010112'); // true

// A malformed value fails with the rule it broke.
MongolRegistriinDugaar::validate('§Б90010112'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\MongolRegistriinDugaar\MongolRegistriinDugaar;

$typed = 'УБ90010112';
if (MongolRegistriinDugaar::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\MongolRegistriinDugaar\MongolRegistriinDugaar;
use PublicProjects\MongolRegistriinDugaar\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = MongolRegistriinDugaar::validate('§Б90010112');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\MongolRegistriinDugaar\MongolRegistriinDugaar;

$id = MongolRegistriinDugaar::parse('УБ90010112');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// УБ90010112
// stored 12 characters
```

### 4. Normalize before storing

```php
use PublicProjects\MongolRegistriinDugaar\MongolRegistriinDugaar;

echo MongolRegistriinDugaar::compact('УБ90010112'), "\n";

// Prints:
// УБ90010112
```

### 5. Check many values at once

```php
use PublicProjects\MongolRegistriinDugaar\MongolRegistriinDugaar;

$inputs = ['УБ90010112', '§Б90010112', ''];
$accepted = array_values(array_filter($inputs, MongolRegistriinDugaar::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\MongolRegistriinDugaar\MongolRegistriinDugaar;
use PublicProjects\MongolRegistriinDugaar\IdentifierException;

try {
    MongolRegistriinDugaar::parse('§Б90010112');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo MongolRegistriinDugaar::tryParse('§Б90010112') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `УБ90010112` | `null` |
| `УБ9001011` | `ErrorKind::Length` |
| `У190010112` | `ErrorKind::Structure` |
| `УБ90130112` | `ErrorKind::Date` |
| `ӨҮ02270934` | `null` |
| `уб90010112` | `ErrorKind::Characters` |
| `UB90010112` | `ErrorKind::Characters` |
| `§Б90010112` | `ErrorKind::Characters` |

## Format

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

## Validation rules

Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `уб90010112` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `УБ9001011` |
| `ErrorKind::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `У190010112` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `УБ90130112` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `MongolRegistriinDugaar::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `MongolRegistriinDugaar::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `MongolRegistriinDugaar::compact(string $value): string` | The normalized form that is validated and stored. |
| `MongolRegistriinDugaar` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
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
- **Same as Rust.** Results match the Rust crate `mongol-registriin-dugaar` for every input.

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
- Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
