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
