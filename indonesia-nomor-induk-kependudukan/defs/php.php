// ==== indonesia-nomor-induk-kependudukan
private static function validateCompact(string $s): ?ErrorKind
{
    // A NIK is sixteen digits.
    $e = self::checkDigits($s, [16]);
    if ($e !== null) {
        return $e;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (str_starts_with($s, '00')) {
        return ErrorKind::Structure;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    $day = self::field(substr($s, 6, 2));
    if ($day > 40) {
        $day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return self::isMonthDay(self::field(substr($s, 8, 2)), $day) ? null : ErrorKind::Date;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0071014501800001', ErrorKind::Structure);
}
