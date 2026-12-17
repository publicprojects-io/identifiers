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
