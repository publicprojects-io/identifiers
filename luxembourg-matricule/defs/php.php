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
