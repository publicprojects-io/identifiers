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
