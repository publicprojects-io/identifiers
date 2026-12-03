<?php
// PHP twins of ../../defs/2-world.rs: one section per Rust section, same order. See ../FORMAT.md.

// ==== canada-social-insurance-number
private static function validateCompact(string $s): ?ErrorKind
{
    // A SIN is exactly nine digits; anything else is Characters or Length.
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return self::luhnValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksLuhnDigit(): void
{
    $this->expect('046 454 286', null);
    $this->expect('046 454 287', ErrorKind::Checksum);
}

// ==== australia-tax-file-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if (self::weightedSum(self::digitsOf($s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 === 0) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testChecksNineDigitWeights(): void
{
    $this->expect('123 456 782', null);
    $this->expect('123 456 78', ErrorKind::Length);
    $this->expect('123 456 783', ErrorKind::Checksum);
}

// ==== bharat-aadhaar
private static function validateCompact(string $s): ?ErrorKind
{
    // An Aadhaar number is always twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if ($s[0] === '0' || $s[0] === '1') {
        return ErrorKind::Structure;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return self::verhoeffValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testRejectsALeadingOneAndAWrongCheck(): void
{
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    $this->expect('1341 2341 2346', ErrorKind::Structure);
    // The example number with its last digit changed fails the Verhoeff check.
    $this->expect('2341 2341 2345', ErrorKind::Checksum);
}

// ==== chile-rol-unico-nacional
private static function validateCompact(string $s): ?ErrorKind
{
    $n = strlen($s);
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    $shape = $n > 0
        && ($n === 1 || self::isDigits(substr($s, 0, $n - 1)))
        && (self::isDigits($s[$n - 1]) || $s[$n - 1] === 'K');
    // Any other character (a lower-case k included) is reported as Characters.
    if (!$shape) {
        return ErrorKind::Characters;
    }
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if ($n < 2 || $n > 9) {
        return ErrorKind::Length;
    }
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    $body = self::digitsOf(substr($s, 0, $n - 1));
    $sum = 0;
    $count = count($body);
    for ($i = 0; $i < $count; $i++) {
        $sum += $body[$count - 1 - $i] * (2 + $i % 6);
    }
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    $value = 11 - $sum % 11;
    $expected = match ($value) {
        11 => '0',
        10 => 'K',
        default => chr(0x30 + $value),
    };
    // The computed character must equal the last character as given, else Checksum.
    return $expected === $s[$n - 1] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksShortBodyAndKOrZeroCheck(): void
{
    $this->expect('1-9', null);
    $this->expect('100008-K', null);
    $this->expect('100002-0', null);
    $this->expect('100008-k', ErrorKind::Characters);
    $this->expect('12.345.678-0', ErrorKind::Checksum);
}

// ==== uruguay-cedula-de-identidad
private static function validateCompact(string $s): ?ErrorKind
{
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    $e = self::checkDigits($s, [7, 8]);
    if ($e !== null) {
        return $e;
    }
    // The body is everything but the last (check) digit.
    $body = self::digitsOf(substr($s, 0, -1));
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    while (count($body) < 7) {
        array_unshift($body, 0);
    }
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    $check = (10 - self::weightedSum($body, [2, 9, 8, 7, 6, 3, 4]) % 10) % 10;
    // Compare with the last digit as given; a mismatch is Checksum.
    return $check === self::number(substr($s, -1)) ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksSixAndSevenDigitBodies(): void
{
    $this->expect('1.234.567-2', null);
    $this->expect('123.456-1', null);
    $this->expect('123.456-2', ErrorKind::Checksum);
}

// ==== ecuador-cedula-de-identidad
private static function validateCompact(string $s): ?ErrorKind
{
    // A cédula is exactly ten digits.
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    $province = self::field(substr($s, 0, 2));
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!(($province >= 1 && $province <= 24) || $province === 30) || $d[2] > 5) {
        return ErrorKind::Structure;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    $sum = 0;
    for ($i = 0; $i < 9; $i++) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        $product = $d[$i] * ($i % 2 === 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        $sum += $product > 9 ? $product - 9 : $product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - $sum % 10) % 10 === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksProvinceAbroadAndPersonDigit(): void
{
    $this->expect('1710034065', null);
    $this->expect('3010034068', null);
    $this->expect('2510034065', ErrorKind::Structure);
    $this->expect('1760034065', ErrorKind::Structure);
    $this->expect('1710034066', ErrorKind::Checksum);
}

// ==== argentina-codigo-unico-de-identificacion-laboral
private static function validateCompact(string $s): ?ErrorKind
{
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!in_array(substr($s, 0, 2), ['20', '23', '24', '27', '30', '33', '34'], true)) {
        return ErrorKind::Structure;
    }
    $d = self::digitsOf($s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    $check = 11 - self::weightedSum($d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    if ($check === 11) {
        $check = 0;
    }
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return $check !== 10 && $check === $d[10] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('2012345678', ErrorKind::Length);
    $this->expect('00123456786', ErrorKind::Structure);
    $this->expect('30123456786', ErrorKind::Checksum);
}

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

// ==== south-africa-identity-number
private static function validateCompact(string $s): ?ErrorKind
{
    // A South African ID number is thirteen digits.
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!self::isMonthDay(self::field(substr($s, 2, 2)), self::field(substr($s, 4, 2)))) {
        return ErrorKind::Date;
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if ($s[10] !== '0' && $s[10] !== '1') {
        return ErrorKind::Structure;
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return self::luhnValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('8001015009287', ErrorKind::Structure);
}

// ==== singapore-national-registration-identity-card
private static function validateCompact(string $s): ?ErrorKind
{
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!in_array($s[0], ['S', 'T', 'F', 'G'], true) || !self::isDigits(substr($s, 1, 7)) || !self::isUpper($s[8])) {
        return ErrorKind::Structure;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    $offset = $s[0] === 'T' || $s[0] === 'G' ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    $sum = self::weightedSum(self::digitsOf(substr($s, 1, 7)), [2, 7, 6, 5, 4, 3, 2]) + $offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    $table = $s[0] === 'S' || $s[0] === 'T' ? 'JZIHGFEDCBA' : 'XWUTRQPNMLK';
    // The looked-up letter must equal the ninth character, else Checksum.
    return $table[$sum % 11] === $s[8] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('S1234567', ErrorKind::Length);
    $this->expect('01234567D', ErrorKind::Structure);
    $this->expect('F1234567D', ErrorKind::Checksum);
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
private static function validateCompact(string $s): ?ErrorKind
{
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // One letter and nine digits: ten characters.
    if (strlen($s) !== 10) {
        return ErrorKind::Length;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!self::isUpper($s[0]) || !in_array($s[1], ['1', '2', '8', '9'], true) || !self::isDigits(substr($s, 1))) {
        return ErrorKind::Structure;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    $letters = 'ABCDEFGHJKLMNPQRSTUVXYWZIO';
    // The two-digit code for the first letter (its index in that order plus 10).
    $position = strpos($letters, $s[0]);
    $code = ($position === false ? 0 : $position) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    $d = self::digitsOf(substr($s, 1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    $sum = intdiv($code, 10) + $code % 10 * 9 + self::weightedSum($d, [8, 7, 6, 5, 4, 3, 2, 1]) + $d[8];
    // The total must be a multiple of 10, else Checksum.
    return $sum % 10 === 0 ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0123456789', ErrorKind::Structure);
    $this->expect('B123456789', ErrorKind::Checksum);
}

// ==== nihon-kojin-bango
private static function validateCompact(string $s): ?ErrorKind
{
    // An Individual Number (My Number) is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    $d = self::digitsOf(substr($s, 0, 11));
    $weights = [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6];
    $sum = 0;
    for ($i = 0; $i < 11; $i++) {
        $sum += $d[10 - $i] * $weights[$i];
    }
    $remainder = $sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    $check = $remainder <= 1 ? 0 : 11 - $remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return $check === self::number(substr($s, 11)) ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksRemaindersZeroAndOne(): void
{
    $this->expect('1234 5678 9018', null);
    $this->expect('100000000080', null);
    $this->expect('100000000030', null);
    $this->expect('1234 5678 9019', ErrorKind::Checksum);
}

// ==== zhongguo-jumin-shenfenzheng-haoma
private static function validateCompact(string $s): ?ErrorKind
{
    $n = strlen($s);
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    $shape = $n > 0
        && ($n === 1 || self::isDigits(substr($s, 0, $n - 1)))
        && (self::isDigits($s[$n - 1]) || $s[$n - 1] === 'X');
    if (!$shape) {
        return ErrorKind::Characters;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if ($n !== 18) {
        return ErrorKind::Length;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!self::isCalendarDate(self::field(substr($s, 6, 4)), self::field(substr($s, 10, 2)), self::field(substr($s, 12, 2)))) {
        return ErrorKind::Date;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    $weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    $index = self::weightedSum(self::digitsOf(substr($s, 0, 17)), $weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return '10X98765432'[$index] === $s[17] ? null : ErrorKind::Checksum;
}

private static function compactUnchecked(string $value): string
{
    // The number has no separators to strip, so the value is used exactly as given.
    return $value;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('01010519491231002X', ErrorKind::Checksum);
}

public function testChecksCheckXAndLeapYears(): void
{
    $this->expect('11010519491231002X', null);
    $this->expect('110105200002290021', null);
    $this->expect('11010519000229002X', ErrorKind::Date);
    $this->expect('11010519491231002x', ErrorKind::Characters);
    $this->expect('110105491231002', ErrorKind::Length);
}

// ==== yisrael-teudat-zehut
private static function validateCompact(string $s): ?ErrorKind
{
    // The full nine-digit form, including leading zeros, is required.
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    $total = 0;
    foreach (self::digitsOf($s) as $i => $n) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        $product = $n * ($i % 2 === 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        $total += $product > 9 ? $product - 9 : $product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return $total % 10 === 0 ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksNineDigitsAndLuhn(): void
{
    $this->expect('000000018', null);
    $this->expect('18', ErrorKind::Length);
    $this->expect('000000019', ErrorKind::Checksum);
}

// ==== iran-kod-e-melli
private static function validateCompact(string $s): ?ErrorKind
{
    // A national code is ten digits (the first three identify the issuing office).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if (str_repeat($s[0], 10) === $s) {
        return ErrorKind::Structure;
    }
    $d = self::digitsOf($s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    $remainder = self::weightedSum($d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    $check = $remainder < 2 ? $remainder : 11 - $remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return $check === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksRepeatedDigitsAndLowRemainders(): void
{
    $this->expect('0499370899', null);
    $this->expect('0499370090', null);
    $this->expect('0499370041', null);
    $this->expect('1111111111', ErrorKind::Structure);
    $this->expect('0499370890', ErrorKind::Checksum);
}

// ==== al-imarat-raqm-al-huwiyah
private static function validateCompact(string $s): ?ErrorKind
{
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    $e = self::checkDigits($s, [15]);
    if ($e !== null) {
        return $e;
    }
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if (!str_starts_with($s, '784')) {
        return ErrorKind::Structure;
    }
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    return self::luhnValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('084198012345678', ErrorKind::Structure);
    $this->expect('784098012345678', ErrorKind::Checksum);
}

// ==== hong-kong-identity-card
private static function validateCompact(string $s): ?ErrorKind
{
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    $n = strlen($s);
    // The number of leading letters: one for most cards, two for some later series.
    $letters = 0;
    while ($letters < $n && self::isUpper($s[$letters])) {
        $letters++;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    $shape = $letters >= 1 && $letters <= 2
        && $n === $letters + 7
        && self::isDigits(substr($s, $letters, 6))
        && (self::isDigits($s[$n - 1]) || $s[$n - 1] === 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!$shape) {
        return $n >= 8 && $n <= 9 ? ErrorKind::Structure : ErrorKind::Length;
    }
    // Letter values: A is 10 through Z at 35.
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    $values = [$letters === 1 ? 36 : ord($s[0]) - 0x41 + 10, ord($s[$letters - 1]) - 0x41 + 10];
    // Then the six digits, giving eight values in all.
    $values = array_merge($values, self::digitsOf(substr($s, $letters, 6)));
    // The eight values are weighted 9 down to 2 from the left.
    $sum = self::weightedSum($values, [9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    $value = 11 - $sum % 11;
    $expected = match ($value) {
        11 => '0',
        10 => 'A',
        default => chr(0x30 + $value),
    };
    // The computed character must equal the last character, else Checksum.
    return $expected === $s[$n - 1] ? null : ErrorKind::Checksum;
}

private static function compactUnchecked(string $value): string
{
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return str_replace(['(', ')'], '', self::stripSeparators($value));
}
// TESTS
public function testChecksOneAndTwoLetterPrefixes(): void
{
    $this->expect('A123456(3)', null);
    $this->expect('AB123402(A)', null);
    $this->expect('A123404(0)', null);
    $this->expect('ABC12345(6)', ErrorKind::Structure);
    $this->expect('A123456(B)', ErrorKind::Structure);
    $this->expect('A123456(4)', ErrorKind::Checksum);
}

// ==== prathet-thai-lek-prajam-tua-prachachon
private static function validateCompact(string $s): ?ErrorKind
{
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // The first twelve digits are weighted 13 down to 2 from the left.
    $sum = self::weightedSum($d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - $sum % 11) % 10 === $d[12] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0101700203514', ErrorKind::Checksum);
}

// ==== australia-individual-healthcare-identifier
private static function validateCompact(string $s): ?ErrorKind
{
    // An IHI is sixteen digits, in the same format as a card number.
    $e = self::checkDigits($s, [16]);
    if ($e !== null) {
        return $e;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!str_starts_with($s, '800360')) {
        return ErrorKind::Structure;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return self::luhnValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('800360876543210', ErrorKind::Length);
    $this->expect('0003608765432109', ErrorKind::Structure);
    $this->expect('8003600765432109', ErrorKind::Checksum);
}

// ==== united-states-social-security-number
private static function validateCompact(string $s): ?ErrorKind
{
    // An SSN is nine digits.
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // Digits 1-3 are the area number.
    $area = self::field(substr($s, 0, 3));
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if ($area === 0 || $area === 666 || $area >= 900 || substr($s, 3, 2) === '00' || substr($s, 5) === '0000') {
        return ErrorKind::Structure;
    }
    return null;
}
// TESTS
public function testChecksExcludedAreaGroupAndSerial(): void
{
    $this->expect('123-45-6789', null);
    $this->expect('000-45-6789', ErrorKind::Structure);
    $this->expect('666-45-6789', ErrorKind::Structure);
    $this->expect('900-45-6789', ErrorKind::Structure);
    $this->expect('123-00-6789', ErrorKind::Structure);
    $this->expect('123-45-0000', ErrorKind::Structure);
}

// ==== qazaqstan-zheke-saikestendiru-nomiri
private static function validateCompact(string $s): ?ErrorKind
{
    // An IIN is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if ($d[6] < 1 || $d[6] > 6) {
        return ErrorKind::Structure;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    $century = 1800 + intdiv($d[6] - 1, 2) * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!self::isCalendarDate($century + self::field(substr($s, 0, 2)), self::field(substr($s, 2, 2)), self::field(substr($s, 4, 2)))) {
        return ErrorKind::Date;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    $check = self::weightedSum($d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if ($check === 10) {
        $check = self::weightedSum($d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return $check !== 10 && $check === $d[11] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('050101300016', ErrorKind::Checksum);
}

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private static function validateCompact(string $s): ?ErrorKind
{
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // PHP integers are signed, as the first weight is negative.
    $d = self::digitsOf($s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    $sum = self::weightedSum($d, [-1, 5, 7, 9, 4, 6, 10, 5, 7]);
    // The Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo
    // 10 turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return (($sum % 11 + 11) % 11) % 10 === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('300632185', ErrorKind::Length);
    $this->expect('0006321856', ErrorKind::Checksum);
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
private static function validateCompact(string $s): ?ErrorKind
{
    // Both the national ID and the iqama are ten digits.
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if ($s[0] !== '1' && $s[0] !== '2') {
        return ErrorKind::Structure;
    }
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    return self::luhnValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0000000008', ErrorKind::Structure);
    $this->expect('2000000008', ErrorKind::Checksum);
}

// ==== malaysia-kad-pengenalan
private static function validateCompact(string $s): ?ErrorKind
{
    // A MyKad number is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return self::isMonthDay(self::field(substr($s, 2, 2)), self::field(substr($s, 4, 2))) ? null : ErrorKind::Date;
}
// TESTS
public function testChecksMonthDayAndLeapDay(): void
{
    $this->expect('800101-14-5678', null);
    $this->expect('990229-14-5678', null);
    $this->expect('800230-14-5678', ErrorKind::Date);
}

// ==== indonesia-nomor-induk-kependudukan
private static function validateCompact(string $s): ?ErrorKind
{
    // A NIK is sixteen digits.
    $e = self::checkDigits($s, [16]);
    if ($e !== null) {
        return $e;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (str_starts_with($s, '00')) {
        return ErrorKind::Structure;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    $day = self::field(substr($s, 6, 2));
    if ($day > 40) {
        $day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return self::isMonthDay(self::field(substr($s, 8, 2)), $day) ? null : ErrorKind::Date;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0071014501800001', ErrorKind::Structure);
}
