// ==== al-kuwayt-al-raqm-al-madani
private static function validateCompact(string $s): ?ErrorKind
{
    // A Civil ID number is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if ($d[0] < 2 || $d[0] > 3) {
        return ErrorKind::Structure;
    }
    // Map 2 to 1900 and 3 to 2000.
    $century = 1700 + $d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (
        !self::isCalendarDate(
            $century + self::field(substr($s, 1, 2)),
            self::field(substr($s, 3, 2)),
            self::field(substr($s, 5, 2))
        )
    ) {
        return ErrorKind::Date;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    $check = 11 - self::weightedSum($d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return $check < 10 && $check === $d[11] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('29001150123', ErrorKind::Length);
    $this->expect('190011501239', ErrorKind::Structure);
    $this->expect('290013501239', ErrorKind::Date);
    $this->expect('290011501238', ErrorKind::Checksum);
    $this->expect('290011501247', null);
    $this->expect('000000000027', ErrorKind::Structure);
}
