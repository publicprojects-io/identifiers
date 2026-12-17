// ==== malaysia-kad-pengenalan
private static function validateCompact(string $s): ?ErrorKind
{
    // A MyKad number is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return self::isMonthDay(self::field(substr($s, 2, 2)), self::field(substr($s, 4, 2))) ? null : ErrorKind::Date;
}
// TESTS
public function testChecksMonthDayAndLeapDay(): void
{
    $this->expect('800101-14-5678', null);
    $this->expect('990229-14-5678', null);
    $this->expect('800230-14-5678', ErrorKind::Date);
}
