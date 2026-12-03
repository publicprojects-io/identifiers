<?php
// PHP twins of ../../defs/1-europe.rs: one section per Rust section, same order. See ../FORMAT.md.

// ==== nhs-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    $d = self::digitsOf($s);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    $remainder = self::weightedSum($d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    $check = $remainder === 0 ? 0 : 11 - $remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if ($check === 10 || $check !== $d[9]) {
        return ErrorKind::Checksum;
    }
    // All rules passed.
    return null;
}
// TESTS
public function testChecksModulus11AndUnissuedTen(): void
{
    $this->expect('9434765080', null);
    $this->expect('9434765030', ErrorKind::Checksum);
    $this->expect('9434765918', ErrorKind::Checksum);
}

// ==== alba-community-health-index
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly ten of them (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!self::isMonthDay(self::field(substr($s, 2, 2)), self::field(substr($s, 0, 2)))) {
        return ErrorKind::Date;
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    $d = self::digitsOf($s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    $remainder = self::weightedSum($d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 11 minus the remainder, with 11 written as 0.
    $check = $remainder === 0 ? 0 : 11 - $remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if ($check === 10 || $check !== $d[9]) {
        return ErrorKind::Checksum;
    }
    // Date and check digit are both valid.
    return null;
}
// TESTS
public function testRejectsWrongCheckAndBadDate(): void
{
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    $this->expect('0101801239', ErrorKind::Checksum);
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    $this->expect('3201801238', ErrorKind::Date);
    // Nine digits is one short of the required ten.
    $this->expect('010101001', ErrorKind::Length);
}

// ==== belgique-numero-de-registre-national
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    $month = self::field(substr($s, 2, 2));
    $day = self::field(substr($s, 4, 2));
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if ($month > 12 && !($month >= 20 && $month <= 32) && !($month >= 40 && $month <= 52)) {
        return ErrorKind::Date;
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if ($day > 31) {
        return ErrorKind::Date;
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (self::field(substr($s, 6, 3)) === 0) {
        return ErrorKind::Structure;
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    $check = self::number(substr($s, 9));
    $base = self::number(substr($s, 0, 9));
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    $expected = static fn (int $n): int => 97 - ($n % 97);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if ($check === $expected($base) || $check === $expected(2_000_000_000 + $base)) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('20.01.01-001.37', null);
}

public function testChecksCenturyBisMonthsAndSerial(): void
{
    $this->expect('00.01.01-001.05', null);
    $this->expect('85.27.30-033.71', null);
    $this->expect('85.47.30-033.17', null);
    $this->expect('85.00.00-001.38', null);
    $this->expect('85.13.01-001.00', ErrorKind::Date);
    $this->expect('85.07.30-000.61', ErrorKind::Structure);
    $this->expect('85.07.30-033.29', ErrorKind::Checksum);
}

// ==== sverige-personnummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), ten or twelve of them (else Length).
    $e = self::checkDigits($s, [10, 12]);
    if ($e !== null) {
        return $e;
    }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    $ten = strlen($s) === 12 ? substr($s, 2) : $s;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    $mm = self::field(substr($ten, 2, 2));
    $dd = self::field(substr($ten, 4, 2));
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if ($dd > 60) {
        $dd -= 60;
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    $dateOk = strlen($s) === 12
        ? self::isCalendarDate(self::field(substr($s, 0, 4)), $mm, $dd)
        : ($mm >= 1 && $mm <= 12 && $dd >= 1 && $dd <= 31);
    // An impossible date is reported as Date.
    if (!$dateOk) {
        return ErrorKind::Date;
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return self::luhnValid($ten) ? null : ErrorKind::Checksum;
}
private static function compactUnchecked(string $value): string
{
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    return str_replace('+', '', self::stripSeparators($value));
}
// TESTS
public function testChecksPlusCoordinationAndLeapYears(): void
{
    $this->expect('811218+9876', null);
    $this->expect('811278-9873', null);
    $this->expect('20000229-2399', null);
    $this->expect('19000229-2399', ErrorKind::Date);
    $this->expect('19811218-9877', ErrorKind::Checksum);
}

// ==== polska-pesel
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
    $d = self::digitsOf($s);
    // Positions 1-2 are the year within the century.
    $yy = self::field(substr($s, 0, 2));
    // Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    $monthField = self::field(substr($s, 2, 2));
    // Positions 5-6 are the day.
    $dd = self::field(substr($s, 4, 2));
    // Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    // 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    // encode any century, so it is a Date error.
    $century = match (intdiv($monthField, 20)) {
        0 => 1900,
        1 => 2000,
        2 => 2100,
        3 => 2200,
        4 => 1800,
        default => 0,
    };
    if ($century === 0) {
        return ErrorKind::Date;
    }
    // With the century known, the real month is the remainder and the full date must exist
    // (leap years included); otherwise Date.
    if (!self::isCalendarDate($century + $yy, $monthField % 20, $dd)) {
        return ErrorKind::Date;
    }
    // Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
    // weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
    $check = (10 - self::weightedSum($d, [1, 3, 7, 9, 1, 3, 7, 9, 1, 3]) % 10) % 10;
    // The eleventh digit must equal it; otherwise Checksum.
    return $check === $d[10] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksCenturyOffsetsAndLeapYears(): void
{
    $this->expect('99810100006', null);
    $this->expect('00222900009', null);
    $this->expect('00610100006', null);
    $this->expect('00422900009', ErrorKind::Date);
    $this->expect('44051401358', ErrorKind::Checksum);
}

// ==== schweiz-ahv-nummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly thirteen (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (substr($s, 0, 3) !== '756') {
        return ErrorKind::Structure;
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    $d = self::digitsOf($s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    $sum = 0;
    for ($i = 0; $i < 12; $i++) {
        $sum += $d[$i] * ($i % 2 === 0 ? 1 : 3);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - $sum % 10) % 10 === $d[12] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksCountryPrefixAndEan13(): void
{
    $this->expect('756.9217.0706.00', null);
    $this->expect('755.9217.0769.85', ErrorKind::Structure);
    $this->expect('756.9217.0769.84', ErrorKind::Checksum);
}

// ==== france-numero-d-identification-au-repertoire
private static function validateCompact(string $s): ?ErrorKind
{
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    $n = strlen($s);
    if ($n === 0) {
        return ErrorKind::Characters;
    }
    for ($i = 0; $i < $n; $i++) {
        $b = ord($s[$i]);
        if (!(($b >= 0x30 && $b <= 0x39) || $b === 0x41 || $b === 0x42)) {
            return ErrorKind::Characters;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if ($n !== 15) {
        return ErrorKind::Length;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    $department = substr($s, 5, 2);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        !self::isDigits(substr($s, 0, 5))
        || !(self::isDigits($department) || $department === '2A' || $department === '2B')
        || !self::isDigits(substr($s, 7))
    ) {
        return ErrorKind::Structure;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    $body = str_replace('2B', '18', str_replace('2A', '19', substr($s, 0, 13)));
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if (97 - self::modulo($body, 97) === self::number(substr($s, 13))) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('A55081416802538', ErrorKind::Structure);
    $this->expect('055081416802538', ErrorKind::Checksum);
}

// ==== turkiye-tc-kimlik-numarasi
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Numbers are never issued with a leading zero (Structure).
    if ($s[0] === '0') {
        return ErrorKind::Structure;
    }
    // Signed digit values, because the first check subtracts and can go negative.
    $d = self::digitsOf($s);
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    $odd = $d[0] + $d[2] + $d[4] + $d[6] + $d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    $even = $d[1] + $d[3] + $d[5] + $d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if (((($odd * 7 - $even) % 10) + 10) % 10 !== $d[9]) {
        return ErrorKind::Checksum;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    $sum = 0;
    for ($i = 0; $i < 10; $i++) {
        $sum += $d[$i];
    }
    return $sum % 10 === $d[10] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('00000000146', ErrorKind::Structure);
    $this->expect('20000000146', ErrorKind::Checksum);
}

// ==== bulgaria-edinen-grazhdanski-nomer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly ten (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    $d = self::digitsOf($s);
    // Positions 1-2 are the year within the century.
    $yy = self::field(substr($s, 0, 2));
    // Positions 3-4 are the month plus a century offset.
    $monthField = self::field(substr($s, 2, 2));
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    if ($monthField > 40) {
        $century = 2000;
        $month = $monthField - 40;
    } elseif ($monthField > 20) {
        $century = 1800;
        $month = $monthField - 20;
    } else {
        $century = 1900;
        $month = $monthField;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!self::isCalendarDate($century + $yy, $month, self::field(substr($s, 4, 2)))) {
        return ErrorKind::Date;
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    $check = self::weightedSum($d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    return $check === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksCenturyMonthsAndRemainderTen(): void
{
    $this->expect('9921010012', null);
    $this->expect('0042290016', null);
    $this->expect('7501010010', null);
    $this->expect('0022290016', ErrorKind::Date);
    $this->expect('7523169264', ErrorKind::Checksum);
}

// ==== norge-fodselsnummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    $d = self::digitsOf($s);
    // Positions 1-2 are the day and 3-4 the month of birth.
    $day = self::field(substr($s, 0, 2));
    $month = self::field(substr($s, 2, 2));
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if ($day > 40) {
        $day -= 40;
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if ($month > 40) {
        $month -= 40;
    }
    // Positions 5-6 are the year within the century.
    $yy = self::field(substr($s, 4, 2));
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    $serial = self::field(substr($s, 6, 3));
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    if ($serial < 500) {
        $century = 1900;
    } elseif ($serial < 750 && $yy >= 54) {
        $century = 1800;
    } elseif ($serial >= 900 && $yy >= 40) {
        $century = 1900;
    } elseif ($yy < 40) {
        $century = 2000;
    } else {
        return ErrorKind::Date;
    }
    // The resulting full date must exist, leap years included (else Date).
    if (!self::isCalendarDate($century + $yy, $month, $day)) {
        return ErrorKind::Date;
    }
    // Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    // written as 0. A result of 10 is kept as 10 so it can be rejected below.
    $k = static fn (int $sum): int => 11 - $sum % 11 === 11 ? 0 : 11 - $sum % 11;
    // The first check digit (position 10) covers the nine date and individual digits.
    $k1 = $k(self::weightedSum($d, [3, 7, 6, 1, 8, 9, 4, 5, 2]));
    // The second check digit (position 11) covers those nine plus the first check digit.
    $k2 = $k(self::weightedSum($d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]));
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if ($k1 === $d[9] && $k2 === $d[10] && $k1 !== 10 && $k2 !== 10) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('81010750160', ErrorKind::Date);
    $this->expect('11010750160', ErrorKind::Checksum);
}

// ==== eesti-isikukood
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    $d = self::digitsOf($s);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if ($d[0] < 1 || $d[0] > 8) {
        return ErrorKind::Structure;
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    $century = 1800 + intdiv($d[0] - 1, 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (
        !self::isCalendarDate(
            $century + self::field(substr($s, 1, 2)),
            self::field(substr($s, 3, 2)),
            self::field(substr($s, 5, 2)),
        )
    ) {
        return ErrorKind::Date;
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    return self::balticCheck($d) === $d[10] ? null : ErrorKind::Checksum;
}
/**
 * The Estonian and Lithuanian check digit over the first ten digits of $d: the weighted sum
 * with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
 * second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
 *
 * @param list<int> $d
 */
private static function balticCheck(array $d): int
{
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    $check = self::weightedSum($d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if ($check === 10) {
        $check = self::weightedSum($d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if ($check === 10) {
            $check = 0;
        }
    }
    // The resulting single digit, 0 to 9.
    return $check;
}
// TESTS
public function testChecksTwoPassModulus11AndCentury(): void
{
    $this->expect('50002290013', null);
    $this->expect('37605030064', null);
    $this->expect('30001010060', null);
    $this->expect('97605030299', ErrorKind::Structure);
    $this->expect('10002290013', ErrorKind::Date);
    $this->expect('37605030290', ErrorKind::Checksum);
}

// ==== rodne-cislo
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    $e = self::checkDigits($s, [9, 10]);
    if ($e !== null) {
        return $e;
    }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    $yy = self::field(substr($s, 0, 2));
    $month = self::field(substr($s, 2, 2));
    $day = self::field(substr($s, 4, 2));
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (strlen($s) === 9 && $yy >= 54) {
        return ErrorKind::Structure;
    }
    // Women have 50 added to the month; remove it.
    if ($month > 50) {
        $month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if ($month > 20) {
        $month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    $year = strlen($s) === 10 && $yy < 54 ? 2000 + $yy : 1900 + $yy;
    // The full date must exist in that year (else Date).
    if (!self::isCalendarDate($year, $month, $day)) {
        return ErrorKind::Date;
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (strlen($s) === 9) {
        return null;
    }
    // Positions 1-9 and the check digit in position 10.
    $first9 = self::number(substr($s, 0, 9));
    $check = self::number(substr($s, 9));
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (self::number($s) % 11 === 0 || ($first9 % 11 === 10 && $check === 0)) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testChecksNineDigitOverflowMonthAndMod11(): void
{
    $this->expect('530101/123', null);
    $this->expect('540101/123', ErrorKind::Structure);
    $this->expect('047101/0012', null);
    $this->expect('800101/0040', null);
    $this->expect('010229/0016', ErrorKind::Date);
    $this->expect('736028/5164', ErrorKind::Checksum);
}

// ==== magyarorszag-taj-szam
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly nine (else Length).
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    $d = self::digitsOf($s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if (self::weightedSum($d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 === $d[8]) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testChecksAlternatingThreeSevenWeights(): void
{
    $this->expect('111 111 110', null);
    $this->expect('123 456 788', null);
    $this->expect('111 111 111', ErrorKind::Checksum);
}

// ==== rossiya-snils
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    $sum = self::weightedSum(self::digitsOf($s), [9, 8, 7, 6, 5, 4, 3, 2, 1]);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    if ($sum < 100) {
        $check = $sum;
    } elseif ($sum % 101 === 100) {
        $check = 0;
    } else {
        $check = $sum % 101;
    }
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return $check === self::number(substr($s, 9)) ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksHundredAndHundredOneThresholds(): void
{
    $this->expect('112-233-445 95', null);
    $this->expect('22222207800', null);
    $this->expect('22222207900', null);
    $this->expect('99999999093', null);
    $this->expect('22222207801', ErrorKind::Checksum);
}

// ==== suomi-henkilotunnus
private static function validateCompact(string $s): ?ErrorKind
{
    // Work on bytes so single positions can be matched directly.
    $n = strlen($s);
    $ascii = true;
    for ($i = 0; $i < $n; $i++) {
        if (ord($s[$i]) >= 0x80) {
            $ascii = false;
        }
    }
    // Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
    // sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
    // digits (individual number); position 11 a digit or upper-case check character.
    $sign = $n > 6 ? ord($s[6]) : 0;
    $shape = $ascii
        && $n === 11
        && self::isDigits(substr($s, 0, 6))
        && ($sign === 0x2B || $sign === 0x2D
            || ($sign >= 0x41 && $sign <= 0x46) || ($sign >= 0x55 && $sign <= 0x59))
        && self::isDigits(substr($s, 7, 3))
        && self::isUpperAlnum($s[10]);
    // A string of the right length (in characters) has a wrong character somewhere, so it is
    // reported as Characters; any other length is Length.
    if (!$shape) {
        return self::charCount($s) === 11 ? ErrorKind::Characters : ErrorKind::Length;
    }
    // The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    $century = 1900;
    if ($sign === 0x2B) {
        $century = 1800;
    } elseif ($sign >= 0x41 && $sign <= 0x46) {
        $century = 2000;
    }
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (
        !self::isCalendarDate(
            $century + self::field(substr($s, 4, 2)),
            self::field(substr($s, 2, 2)),
            self::field(substr($s, 0, 2)),
        )
    ) {
        return ErrorKind::Date;
    }
    // Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    // even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
    $serial = self::field(substr($s, 7, 3));
    if ($serial < 2 || $serial > 899) {
        return ErrorKind::Structure;
    }
    // The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
    // sign left out.
    $number = self::number(substr($s, 0, 6) . substr($s, 7, 3));
    // The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
    // are left out because they are easily confused with other characters.
    $table = '0123456789ABCDEFHJKLMNPRSTUVWXY';
    // The remainder modulo 31 picks the character (it is always below 31, so the fallback
    // to 0 is never used).
    $index = $number % 31;
    // Position 11 must be that character; otherwise Checksum.
    return $table[$index] === $s[10] ? null : ErrorKind::Checksum;
}
private static function compactUnchecked(string $value): string
{
    // Only spaces are removed: "-" and "+" are century signs and must stay in the value.
    return str_replace(' ', '', $value);
}
// TESTS
public function testCoversProseExample(): void
{
    $this->expect('311280-888Y', null);
}

public function testChecksCenturySignsSerialAndLeapYear(): void
{
    $this->expect('131052+308T', null);
    $this->expect('131052U308T', null);
    $this->expect('290200A002C', null);
    $this->expect('290200+002C', ErrorKind::Date);
    $this->expect('131052-001B', ErrorKind::Structure);
    $this->expect('131052-900T', ErrorKind::Structure);
    $this->expect('131052-308A', ErrorKind::Checksum);
}

// ==== italia-codice-fiscale
private static function validateCompact(string $s): ?ErrorKind
{
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    $omocodia = 'LMNPQRSTUV';
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    $months = 'ABCDEHLMPRST';
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    $odd = [
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    ];
    // Only digits and upper-case letters may appear (else Characters).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Always sixteen characters (else Length).
    if (strlen($s) !== 16) {
        return ErrorKind::Length;
    }
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    $numeric = static fn (string $c): bool => self::isDigits($c) || strpos($omocodia, $c) !== false;
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    $shape = self::isUpper(substr($s, 0, 6))
        && $numeric($s[6])
        && $numeric($s[7])
        && self::isUpper($s[8])
        && $numeric($s[9])
        && $numeric($s[10])
        && self::isUpper($s[11])
        && $numeric($s[12]) && $numeric($s[13]) && $numeric($s[14])
        && self::isUpper($s[15]);
    if (!$shape) {
        return ErrorKind::Structure;
    }
    // Read a numeric position back as its digit, undoing any omocodia replacement. The
    // position is always below 10, so the fallback to 0 is never used.
    $digit = static function (string $c) use ($omocodia): int {
        $i = strpos($omocodia, $c);
        return $i !== false ? $i : ord($c) - 0x30;
    };
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    $month = strpos($months, $s[8]);
    if ($month === false) {
        return ErrorKind::Date;
    }
    // Positions 10-11 are the day of birth.
    $day = $digit($s[9]) * 10 + $digit($s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if ($day > 40) {
        $day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!self::isMonthDay($month + 1, $day)) {
        return ErrorKind::Date;
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    $sum = 0;
    for ($i = 0; $i < 15; $i++) {
        $c = ord($s[$i]);
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        $value = $c <= 0x39 ? $c - 0x30 : $c - 0x41;
        $sum += $i % 2 === 0 ? $odd[$value] : $value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return ord($s[15]) - 0x41 === $sum % 26 ? null : ErrorKind::Checksum;
}
private static function compactUnchecked(string $value): string
{
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return str_replace(' ', '', $value);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('RSSMRA62B25E205I', null);
    $this->expect('RSSMRA62B25E205Y', ErrorKind::Checksum);
}

public function testChecksFemaleDayAndOmocodia(): void
{
    $this->expect('RSSMRA85T50A562W', null);
    $this->expect('RSSMRA85T10A56NH', null);
    $this->expect('RSSMRA85G10A562S', ErrorKind::Date);
    $this->expect('RSSMRA85B70A562S', ErrorKind::Date);
    $this->expect('RSSMRA85T101562S', ErrorKind::Structure);
}

// ==== portugal-numero-de-identificacao-fiscal
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly nine (else Length).
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    $d = self::digitsOf($s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    $check = 11 - self::weightedSum($d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return ($check >= 10 ? 0 : $check) === $d[8] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksTenAndElevenMapToZero(): void
{
    $this->expect('123456789', null);
    $this->expect('200000080', null);
    $this->expect('200000020', null);
    $this->expect('123456780', ErrorKind::Checksum);
}

// ==== latvija-personas-kods
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (substr($s, 0, 2) === '32') {
        return null;
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    $d = self::digitsOf($s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if ($d[6] > 2) {
        return ErrorKind::Structure;
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    $century = 1800 + $d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (
        !self::isCalendarDate(
            $century + self::field(substr($s, 4, 2)),
            self::field(substr($s, 2, 2)),
            self::field(substr($s, 0, 2)),
        )
    ) {
        return ErrorKind::Date;
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    $sum = self::weightedSum($d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2]);
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    $check = (((1101 - $sum) % 11) + 11) % 11 % 10;
    // The eleventh digit must match; otherwise Checksum.
    return $check === $d[10] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksModernPrefixAndLegacyCentury(): void
{
    $this->expect('32009999999', null);
    $this->expect('290200-20017', null);
    $this->expect('290200-00017', ErrorKind::Date);
    $this->expect('161175-39997', ErrorKind::Structure);
    $this->expect('161175-19998', ErrorKind::Checksum);
}

// ==== lietuva-asmens-kodas
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    $d = self::digitsOf($s);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if ($d[0] < 1 || $d[0] > 6) {
        return ErrorKind::Structure;
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    $century = 1800 + intdiv($d[0] - 1, 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (
        !self::isCalendarDate(
            $century + self::field(substr($s, 1, 2)),
            self::field(substr($s, 3, 2)),
            self::field(substr($s, 5, 2)),
        )
    ) {
        return ErrorKind::Date;
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    $check = self::weightedSum($d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if ($check === 10) {
        $check = self::weightedSum($d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If that is 10 as well, the check digit is 0.
        if ($check === 10) {
            $check = 0;
        }
    }
    // The eleventh digit must match; otherwise Checksum.
    return $check === $d[10] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('03309240064', ErrorKind::Structure);
    $this->expect('33319240064', ErrorKind::Date);
    $this->expect('13309240064', ErrorKind::Checksum);
}

// ==== hrvatska-osobni-identifikacijski-broj
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
    // date or other meaning, so the check is the only rule.
    $d = self::digitsOf($s);
    // ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    // 10 (with 0 replaced by 10), then double modulo 11.
    $a = 10;
    for ($i = 0; $i < 10; $i++) {
        // Add the digit modulo 10.
        $a = ($a + $d[$i]) % 10;
        // Use 10 instead of 0, so the doubling below never collapses to 0.
        if ($a === 0) {
            $a = 10;
        }
        // Double modulo 11.
        $a = $a * 2 % 11;
    }
    // The check digit is 11 minus the final value, with 10 written as 0.
    $check = 11 - $a === 10 ? 0 : 11 - $a;
    // The eleventh digit must match; otherwise Checksum.
    return $check === $d[10] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksIso7064Mod1110(): void
{
    $this->expect('69435151530', null);
    $this->expect('10000000000', null);
    $this->expect('69435151531', ErrorKind::Checksum);
}

// ==== slovenija-emso
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly thirteen (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    $d = self::digitsOf($s);
    // Positions 5-7 are the last three digits of the year of birth.
    $yyy = self::field(substr($s, 4, 3));
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    $year = $yyy < 100 ? 2000 + $yyy : 1000 + $yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!self::isCalendarDate($year, self::field(substr($s, 2, 2)), self::field(substr($s, 0, 2)))) {
        return ErrorKind::Date;
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    $check = 11 - self::weightedSum($d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    if ($check === 11) {
        $check = 0;
    }
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    return $check !== 10 && $check === $d[12] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksMillenniumYearAndUnissuedTen(): void
{
    $this->expect('2902000500004', null);
    $this->expect('0101006500030', null);
    $this->expect('0101006500090', ErrorKind::Checksum);
    $this->expect('2902900500004', ErrorKind::Date);
}

// ==== romania-cod-numeric-personal
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly thirteen (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    $d = self::digitsOf($s);
    // The first digit is 1-9; 0 is never used (Structure).
    if ($d[0] === 0) {
        return ErrorKind::Structure;
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    $county = self::field(substr($s, 7, 2));
    if (!(($county >= 1 && $county <= 46) || $county === 51 || $county === 52)) {
        return ErrorKind::Structure;
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    $month = self::field(substr($s, 3, 2));
    $day = self::field(substr($s, 5, 2));
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    $century = match ($d[0]) {
        1, 2 => 1900,
        3, 4 => 1800,
        5, 6 => 2000,
        default => null,
    };
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    $dateOk = $century !== null
        ? self::isCalendarDate($century + self::field(substr($s, 1, 2)), $month, $day)
        : self::isMonthDay($month, $day);
    // An impossible date is reported as Date.
    if (!$dateOk) {
        return ErrorKind::Date;
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    $remainder = self::weightedSum($d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return ($remainder === 10 ? 1 : $remainder) === $d[12] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksCountiesForeignersAndRemainderTen(): void
{
    $this->expect('5000229510010', null);
    $this->expect('7990229010012', null);
    $this->expect('1800101010041', null);
    $this->expect('0800101221144', ErrorKind::Structure);
    $this->expect('1800101471144', ErrorKind::Structure);
    $this->expect('3000229010010', ErrorKind::Date);
    $this->expect('1800101221145', ErrorKind::Checksum);
}

// ==== osterreich-sozialversicherungsnummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly ten (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    $d = self::digitsOf($s);
    // Serial numbers never start with 0 (Structure).
    if ($d[0] === 0) {
        return ErrorKind::Structure;
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!self::isMonthDay(self::field(substr($s, 6, 2)), self::field(substr($s, 4, 2)))) {
        return ErrorKind::Date;
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    $remainder = self::weightedSum($d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    return $remainder !== 10 && $remainder === $d[3] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0237010180', ErrorKind::Structure);
}

// ==== island-kennitala
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly ten (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
    $d = self::digitsOf($s);
    // The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    // value is not used (Structure).
    $century = match ($d[9]) {
        8 => 1800,
        9 => 1900,
        0 => 2000,
        default => null,
    };
    if ($century === null) {
        return ErrorKind::Structure;
    }
    // Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    $day = self::field(substr($s, 0, 2));
    // Remove the organisation offset to get the real day.
    if ($day > 40) {
        $day -= 40;
    }
    // Positions 5-6 year and 3-4 month; the full date must exist (else Date).
    if (!self::isCalendarDate($century + self::field(substr($s, 4, 2)), self::field(substr($s, 2, 2)), $day)) {
        return ErrorKind::Date;
    }
    // Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
    // remainder modulo 11, with 11 written as 0.
    $check = 11 - self::weightedSum($d, [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    if ($check === 11) {
        $check = 0;
    }
    // A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
    return $check !== 10 && $check === $d[8] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksOrganisationDayCenturyAndTen(): void
{
    $this->expect('5201740019', null);
    $this->expect('2902000080', null);
    $this->expect('1201740709', ErrorKind::Checksum);
    $this->expect('1201743391', ErrorKind::Structure);
    $this->expect('2902000088', ErrorKind::Date);
}

// ==== deutschland-krankenversichertennummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Always ten characters (else Length).
    if (strlen($s) !== 10) {
        return ErrorKind::Length;
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!self::isUpper($s[0]) || !self::isDigits(substr($s, 1))) {
        return ErrorKind::Structure;
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    $position = ord($s[0]) - 0x41 + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    $digits = [intdiv($position, 10), $position % 10];
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    $digits = array_merge($digits, self::digitsOf(substr($s, 1, 8)));
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    $sum = 0;
    foreach ($digits as $i => $n) {
        $product = $n * ($i % 2 === 0 ? 1 : 2);
        $sum += intdiv($product, 10) + $product % 10;
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return $sum % 10 === ord($s[9]) - 0x30 ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0123456780', ErrorKind::Structure);
}

// ==== polska-numer-identyfikacji-podatkowej
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly ten (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    $d = self::digitsOf($s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    $remainder = self::weightedSum($d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return $remainder !== 10 && $remainder === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0234563218', ErrorKind::Checksum);
}

// ==== united-kingdom-national-insurance-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    $firstOk = static fn (string $c): bool => self::isUpper($c) && strpos('DFIQUV', $c) === false;
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    $shape = $firstOk($s[0])
        && $firstOk($s[1])
        && $s[1] !== 'O'
        && self::isDigits(substr($s, 2, 6))
        && strpos('ABCD', $s[8]) !== false;
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!$shape || in_array(substr($s, 0, 2), ['BG', 'GB', 'KN', 'NK', 'NT', 'TN', 'ZZ'], true)) {
        return ErrorKind::Structure;
    }
    // There is no check digit, so the shape is all that can be verified.
    return null;
}
// TESTS
public function testCoversProseExample(): void
{
    $this->expect('AB123456A', null);
}

// ==== danmark-personnummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly ten (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Positions 5-6 are the year within the century.
    $yy = self::field(substr($s, 4, 2));
    // Position 7, the first of the four serial digits, encodes the century.
    $d7 = self::field(substr($s, 6, 1));
    // CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    // 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    if ($d7 <= 3) {
        $century = 1900;
    } elseif ($d7 === 4 || $d7 === 9) {
        $century = $yy <= 36 ? 2000 : 1900;
    } else {
        $century = $yy <= 57 ? 2000 : 1800;
    }
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
    // (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    // no checksum is enforced.
    if (self::isCalendarDate($century + $yy, self::field(substr($s, 2, 2)), self::field(substr($s, 0, 2)))) {
        return null;
    }
    return ErrorKind::Date;
}
// TESTS
public function testChecksSeventhDigitCenturyMatrix(): void
{
    $this->expect('290200-4000', null);
    $this->expect('290200-0000', ErrorKind::Date);
    $this->expect('290258-5000', ErrorKind::Date);
    $this->expect('290240-9000', null);
}

// ==== espana-codigo-de-identificacion-fiscal
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Eight digits plus one letter: nine characters (else Length).
    if (strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!self::isDigits(substr($s, 0, 8)) || !self::isUpper($s[8])) {
        return ErrorKind::Structure;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    $table = 'TRWAGMYFPDXBNJZSQVHLCKE';
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    $index = self::number(substr($s, 0, 8)) % 23;
    // Position 9 must be that letter; otherwise Checksum.
    return $table[$index] === $s[8] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('99111222J', null);
    $this->expect('99111222M', ErrorKind::Checksum);
}

// ==== nederland-burgerservice-nummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly nine (else Length).
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // Signed digit values, because the last digit has a negative weight.
    $d = self::digitsOf($s);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    $sum = self::weightedSum($d, [9, 8, 7, 6, 5, 4, 3, 2, -1]);
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    return $sum % 11 === 0 && $sum !== 0 ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksElfproefAndRejectsAllZeros(): void
{
    $this->expect('111222333', null);
    $this->expect('000000000', ErrorKind::Checksum);
    $this->expect('111222334', ErrorKind::Checksum);
}

// ==== luxembourg-matricule
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly thirteen (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (
        !self::isCalendarDate(
            self::field(substr($s, 0, 4)),
            self::field(substr($s, 4, 2)),
            self::field(substr($s, 6, 2)),
        )
    ) {
        return ErrorKind::Date;
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    $luhn = self::luhnValid(substr($s, 0, 12));
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    $verhoeff = self::verhoeffValid(substr($s, 0, 11) . substr($s, 12));
    // Both check digits must hold; either failing is Checksum.
    return $luhn && $verhoeff ? null : ErrorKind::Checksum;
}
// TESTS
public function testRejectsEachCheckDigit(): void
{
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    $this->expect('1893120105742', ErrorKind::Checksum);
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    $this->expect('1893120105733', ErrorKind::Checksum);
    // Month 13 does not exist, so the date rule fires before either check digit.
    $this->expect('1893130105732', ErrorKind::Date);
}

public function testCoversWorkedCases(): void
{
    $this->expect('189312010573', ErrorKind::Length);
}
