# PHP validator definitions

`<crate>/defs/php.php` are the PHP twins of `<crate>/defs/rust.rs` (and of the Go port
`<crate>/defs/go.go`, which has the same byte string model): one section per Rust section,
same order, same `// ==== name` header. `generate_php.py` takes each package's names,
documentation, example, compaction note and worked examples from the **Rust** def, so the
languages cannot drift; from the PHP def it takes only the code and the extra tests. The
section's code is pasted inside the identifier's `final class` (namespace
`PublicProjects\<Ty>`, `declare(strict_types=1)`), so every function is a `private static`
method, and helpers are called as `self::name(...)`. Each def file starts with a `<?php` line
and a comment before its first section; that preamble is ignored.

## Section shape

```php
// ==== nhs-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // Weights 10 down to 2 over the first nine digits, modulo 11.
    $remainder = self::weightedSum($d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    $check = $remainder === 0 ? 0 : 11 - $remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued.
    if ($check === 10 || $check !== $d[9]) {
        return ErrorKind::Checksum;
    }
    return null;
}
// TESTS
public function testRejectsAWrongCheckDigit(): void
{
    // The last digit is one more than the check digit.
    $this->expect('9434765918', ErrorKind::Checksum);
    // A valid number.
    $this->expect('9434765919', null);
}
```

## Rules

- Only the `// ==== name` line is needed as a header.
- `private static function validateCompact(string $s): ?ErrorKind` returns `null` when valid,
  otherwise `ErrorKind::Characters`, `Length`, `Checksum`, `Date` or `Structure` — exactly what
  the Rust `validate_compact` returns for the same input, for **every** input including
  non-ASCII. It must never raise a warning or notice (an out-of-range string offset is a
  warning: check lengths first), never throw, and never overflow into a float.
  `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets
  `private static function compactUnchecked(string $value): string` with identical results.
  Other private helpers keep their Rust meaning, in camelCase (`baltic_check` ->
  `balticCheck`), as `private static function`. A Rust `pub fn` (`luhn_check_passes`) becomes a
  `public static function` (`luhnCheckPasses`) with a PHPDoc block.
- Shared helpers (from `generator/php/helpers.php`, copied in as needed): `stripSeparators,
  isDigits, isUpper, isUpperAlnum, checkDigits (string, list<int> $lengths, returns ?ErrorKind),
  digitsOf (list<int>), number (int, saturating at PHP_INT_MAX), field (int, saturating at
  u32::MAX like Rust), weightedSum (list<int>, list<int>), modulo (string, int), luhnValid,
  verhoeffValid, isCalendarDate, isMonthDay, charCount` (`charCount` is Rust's
  `s.chars().count()`: the UTF-8 code point count, without mbstring).
- PHP strings are bytes, exactly like Rust's `&str`, so port from the Rust (the Go port is the
  closest existing twin): `s.len()` is `strlen($s)`, `s.as_bytes()[i]` is `ord($s[$i])`,
  `&s[a..b]` is `substr($s, $a, $b - $a)`, a byte literal `b'A'` is `0x41` or `ord('A')`.
  Rust `rem_euclid(n)` is `(($x % $n) + $n) % $n`. Integer division is `intdiv`, never `/`.
  Rust `str::trim` removes Unicode White_Space, PHP `trim` only ASCII: port it byte-exactly (see
  the Go port). Do not use `mbstring`, `ctype` or `intl`: core functions only (`strlen`, `ord`,
  `chr`, `substr`, `str_replace`, `strpos`, `in_array`, `count`, `min`, `max`, `intdiv`,
  `str_repeat`, `strtr`, ...). Regular expressions (`preg_*`) are allowed only when clearly
  byte-exact (no `u` flag).
- Lists are `list<int>`/`list<string>` arrays; annotate array parameters and returns with
  PHPDoc (`@param list<int> $d`), because the code is analysed by PHPStan at level max with
  strict rules: booleans only in conditions, `===` and `!==` only, no implicit casts, no
  dynamic calls.
- Carry over every explanatory `//` comment from the Rust section. Do not write a helper name
  followed by `(` inside a comment.
- Tests after `// TESTS` are PHPUnit methods `public function testXxx(): void` inside the
  generated test class (`final class <Ty>Test extends TestCase`), which imports `ErrorKind`,
  `IdentifierException` and the identifier class, and provides
  `$this->expect(string $value, ?ErrorKind $expected)` (`null` means valid). Write the
  identifier class as `Identifier::` (for example `Identifier::luhnCheckPasses('...')`,
  `Identifier::compact('...')`); the generator replaces it with the real class name. Use
  `self::assertTrue`, `self::assertSame`, and so on. Port every Rust test in the section, with
  its comments. Name methods `test` + the Rust test name in PascalCase; do not use the
  generated names `testExampleIsValidAndEveryConstructorAgrees`, `testWorkedExamples`,
  `testCompactIsIdempotent`, `testValidationIsTotal`,
  `testErrorsNameTheRuleAndNeverEchoTheInput`.
- Four spaces of indentation, PSR-12 layout: braces of functions on their own line, braces on
  every `if`.

## Workflow

PHP is not needed on the host: `check.sh` and the difftest runner use Docker (`php:8.3-cli`,
and `composer:2` once to install PHPUnit and PHPStan into `$PHP_TOOLS`, by default
`target/php-tools`).

```sh
python3 -I generator/php/generate_php.py <slug-or-crate>...      # writes <crate>/implementations/php/
generator/php/check.sh $(python3 -I generator/lang_common.py php 1-europe.rs)
python3 -I generator/difftest_langs.py --lang php --work php-1 <slug-or-crate>...
```

`check.sh` runs, per package: `php -l` on every file, PHPStan (level max, strict rules) on
`src` and `tests`, and PHPUnit with warnings, notices and deprecations as failures.
