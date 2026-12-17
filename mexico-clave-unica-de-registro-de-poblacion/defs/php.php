// ==== mexico-clave-unica-de-registro-de-poblacion
private static function validateCompact(string $s): ?ErrorKind
{
    $n = strlen($s);
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters. Ñ is the two UTF-8 bytes C3 91.
    if ($n === 0) {
        return ErrorKind::Characters;
    }
    for ($i = 0; $i < $n; $i++) {
        $c = ord($s[$i]);
        if (($c >= 0x30 && $c <= 0x39) || ($c >= 0x41 && $c <= 0x5A)) {
            continue;
        }
        if ($c === 0xC3 && $i + 1 < $n && ord($s[$i + 1]) === 0x91) {
            $i++;
            continue;
        }
        return ErrorKind::Characters;
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (self::charCount($s) !== 18) {
        return ErrorKind::Length;
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if ($n !== 18) {
        return ErrorKind::Structure;
    }
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    $shape = self::isUpper(substr($s, 0, 4))
        && self::isDigits(substr($s, 4, 6))
        && in_array($s[10], ['H', 'M', 'X'], true)
        && self::isUpper(substr($s, 11, 5))
        && self::isUpperAlnum($s[16])
        && self::isDigits($s[17]);
    // A character of the right kind in the wrong place is Structure.
    if (!$shape) {
        return ErrorKind::Structure;
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!self::isMonthDay(self::field(substr($s, 6, 2)), self::field(substr($s, 8, 2)))) {
        return ErrorKind::Date;
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    $sum = 0;
    for ($i = 0; $i < 17; $i++) {
        $c = ord($s[$i]);
        if ($c <= 0x39) {
            $value = $c - 0x30;
        } elseif ($c <= 0x4E) {
            $value = $c - 0x41 + 10;
        } else {
            $value = $c - 0x41 + 11;
        }
        $sum += $value * (18 - $i);
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - $sum % 10) % 10 === ord($s[17]) - 0x30 ? null : ErrorKind::Checksum;
}

private static function compactUnchecked(string $value): string
{
    // A CURP has no separators to strip, so the value is used exactly as given.
    return $value;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('GODE561231HDFRRN0', ErrorKind::Length);
    $this->expect('0ODE561231HDFRRN00', ErrorKind::Structure);
    $this->expect('GODE560231HDFRRN00', ErrorKind::Date);
    $this->expect('AODE561231HDFRRN00', ErrorKind::Checksum);
}

public function testChecksSexLetterAndEnye(): void
{
    $this->expect('GODE560229XDFRRN04', null);
    $this->expect('GODE561231ÑDFRRN00', ErrorKind::Structure);
    $this->expect('GODE561231ZDFRRN00', ErrorKind::Structure);
}
