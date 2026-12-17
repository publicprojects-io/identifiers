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
