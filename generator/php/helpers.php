<?php
// Private helper snippets for the PHP packages, the PHP twins of ../helpers.rs and ../go/helpers.go.
// The generator copies into each package only the snippets its validator uses (and their
// dependencies), as private static methods of the identifier class, so every package is
// self-contained and shares no code.
// Format: "// ---- name: dep dep ..." then the snippet.
//
// PHP strings are bytes, as Rust's &str is UTF-8 bytes, so strlen($s), $s[$i] and substr mean
// exactly what Rust's s.len(), s.as_bytes()[i] and &s[a..b] mean. The character tests below
// match ASCII bytes only. Arithmetic stays inside PHP's 64-bit int: number saturates.

// ---- stripSeparators:
/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 */
private static function stripSeparators(string $value): string
{
    return str_replace([' ', '.', '-', '/'], '', $value);
}

// ---- isDigits:
/**
 * True when $s is non-empty and every byte is an ASCII digit.
 */
private static function isDigits(string $s): bool
{
    $n = strlen($s);
    if ($n === 0) {
        return false;
    }
    for ($i = 0; $i < $n; $i++) {
        $b = ord($s[$i]);
        if ($b < 0x30 || $b > 0x39) {
            return false;
        }
    }
    return true;
}

// ---- isUpper:
/**
 * True when $s is non-empty and every byte is an ASCII upper-case letter.
 */
private static function isUpper(string $s): bool
{
    $n = strlen($s);
    if ($n === 0) {
        return false;
    }
    for ($i = 0; $i < $n; $i++) {
        $b = ord($s[$i]);
        if ($b < 0x41 || $b > 0x5A) {
            return false;
        }
    }
    return true;
}

// ---- isUpperAlnum:
/**
 * True when $s is non-empty and every byte is an ASCII digit or upper-case letter.
 */
private static function isUpperAlnum(string $s): bool
{
    $n = strlen($s);
    if ($n === 0) {
        return false;
    }
    for ($i = 0; $i < $n; $i++) {
        $b = ord($s[$i]);
        if (!(($b >= 0x30 && $b <= 0x39) || ($b >= 0x41 && $b <= 0x5A))) {
            return false;
        }
    }
    return true;
}

// ---- checkDigits: isDigits
/**
 * Every byte a digit (else Characters), and one of the allowed lengths (else Length).
 *
 * @param list<int> $lengths
 */
private static function checkDigits(string $s, array $lengths): ?ErrorKind
{
    if (!self::isDigits($s)) {
        return ErrorKind::Characters;
    }
    if (!in_array(strlen($s), $lengths, true)) {
        return ErrorKind::Length;
    }
    return null;
}

// ---- digitsOf:
/**
 * The value of each byte of an all-digit string (any other byte wraps as Rust's u8 does).
 *
 * @return list<int>
 */
private static function digitsOf(string $s): array
{
    $digits = [];
    $n = strlen($s);
    for ($i = 0; $i < $n; $i++) {
        $digits[] = (ord($s[$i]) - 0x30) & 0xFF;
    }
    return $digits;
}

// ---- number:
/**
 * The decimal value of an all-digit string; a value too large saturates.
 */
private static function number(string $s): int
{
    $n = 0;
    $len = strlen($s);
    for ($i = 0; $i < $len; $i++) {
        $d = (ord($s[$i]) - 0x30) & 0xFF;
        $n = $n > intdiv(PHP_INT_MAX - $d, 10) ? PHP_INT_MAX : $n * 10 + $d;
    }
    return $n;
}

// ---- field: number
/**
 * The decimal value of a short all-digit field (a day, a month, a year); saturates at the
 * largest 32-bit unsigned value, as Rust's u32 does.
 */
private static function field(string $s): int
{
    return min(self::number($s), 0xFFFFFFFF);
}

// ---- weightedSum:
/**
 * The sum of each digit times its weight, over as many digits as there are weights.
 *
 * @param list<int> $digits
 * @param list<int> $weights
 */
private static function weightedSum(array $digits, array $weights): int
{
    $sum = 0;
    $n = min(count($digits), count($weights));
    for ($i = 0; $i < $n; $i++) {
        $sum += $digits[$i] * $weights[$i];
    }
    return $sum;
}

// ---- modulo:
/**
 * $digits (an all-digit string) modulo $n, digit by digit, so a long number stays exact.
 */
private static function modulo(string $digits, int $n): int
{
    $r = 0;
    $len = strlen($digits);
    for ($i = 0; $i < $len; $i++) {
        $r = ($r * 10 + ((ord($digits[$i]) - 0x30) & 0xFF)) % $n;
    }
    return $r;
}

// ---- luhnValid: isDigits
/**
 * True when $digits (check digit last) passes the Luhn check (ISO/IEC 7812-1).
 */
private static function luhnValid(string $digits): bool
{
    if (!self::isDigits($digits)) {
        return false;
    }
    $sum = 0;
    $n = strlen($digits);
    for ($i = 0; $i < $n; $i++) {
        $d = ord($digits[$n - 1 - $i]) - 0x30;
        if ($i % 2 === 1) {
            $d *= 2;
            if ($d > 9) {
                $d -= 9;
            }
        }
        $sum += $d;
    }
    return $sum % 10 === 0;
}

// ---- verhoeffValid: isDigits
/**
 * True when $digits (check digit last) passes the Verhoeff check.
 */
private static function verhoeffValid(string $digits): bool
{
    $d = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
        [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
        [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
        [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
        [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
        [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
        [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
        [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
    ];
    $p = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
        [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
        [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
        [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
        [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
        [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
        [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
    ];
    if (!self::isDigits($digits)) {
        return false;
    }
    $c = 0;
    $n = strlen($digits);
    for ($i = 0; $i < $n; $i++) {
        $c = $d[$c][$p[$i % 8][ord($digits[$n - 1 - $i]) - 0x30]];
    }
    return $c === 0;
}

// ---- isCalendarDate:
/**
 * True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
 */
private static function isCalendarDate(int $year, int $month, int $day): bool
{
    $leap = ($year % 4 === 0 && $year % 100 !== 0) || $year % 400 === 0;
    $last = match ($month) {
        1, 3, 5, 7, 8, 10, 12 => 31,
        4, 6, 9, 11 => 30,
        2 => $leap ? 29 : 28,
        default => 0,
    };
    return $day >= 1 && $day <= $last;
}

// ---- isMonthDay: isCalendarDate
/**
 * True when month and day could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known.
 */
private static function isMonthDay(int $month, int $day): bool
{
    return self::isCalendarDate(2000, $month, $day);
}

// ---- charCount:
/**
 * The number of Unicode characters in $s, as Rust's chars().count(): every byte that does not
 * continue a UTF-8 sequence starts a character.
 */
private static function charCount(string $s): int
{
    $count = 0;
    $n = strlen($s);
    for ($i = 0; $i < $n; $i++) {
        if ((ord($s[$i]) & 0xC0) !== 0x80) {
            $count++;
        }
    }
    return $count;
}
