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
