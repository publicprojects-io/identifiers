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
