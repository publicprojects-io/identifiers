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
