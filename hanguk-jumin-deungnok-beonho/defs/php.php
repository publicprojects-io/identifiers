// ==== hanguk-jumin-deungnok-beonho
private static function validateCompact(string $s): ?ErrorKind
{
    // Digits only (else Characters), thirteen of them (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    $century = match ($s[6]) {
        '9', '0' => 1800,
        '1', '2', '5', '6' => 1900,
        default => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (self::isCalendarDate($century + self::field(substr($s, 0, 2)), self::field(substr($s, 2, 2)), self::field(substr($s, 4, 2)))) {
        return null;
    }
    return ErrorKind::Date;
}
// TESTS
public function testUsesTheCenturyDigit(): void
{
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    $this->expect('000229-3000000', null);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    $this->expect('000229-1000000', ErrorKind::Date);
}

public function testCoversWorkedCases(): void
{
    $this->expect('800101123456', ErrorKind::Length);
}
