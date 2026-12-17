// ==== qazaqstan-zheke-saikestendiru-nomiri
private static function validateCompact(string $s): ?ErrorKind
{
    // An IIN is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if ($d[6] < 1 || $d[6] > 6) {
        return ErrorKind::Structure;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    $century = 1800 + intdiv($d[6] - 1, 2) * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!self::isCalendarDate($century + self::field(substr($s, 0, 2)), self::field(substr($s, 2, 2)), self::field(substr($s, 4, 2)))) {
        return ErrorKind::Date;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    $check = self::weightedSum($d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if ($check === 10) {
        $check = self::weightedSum($d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return $check !== 10 && $check === $d[11] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('050101300016', ErrorKind::Checksum);
}
