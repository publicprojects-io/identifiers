// ==== belgique-numero-de-registre-national
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    $month = self::field(substr($s, 2, 2));
    $day = self::field(substr($s, 4, 2));
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if ($month > 12 && !($month >= 20 && $month <= 32) && !($month >= 40 && $month <= 52)) {
        return ErrorKind::Date;
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if ($day > 31) {
        return ErrorKind::Date;
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (self::field(substr($s, 6, 3)) === 0) {
        return ErrorKind::Structure;
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    $check = self::number(substr($s, 9));
    $base = self::number(substr($s, 0, 9));
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    $expected = static fn (int $n): int => 97 - ($n % 97);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if ($check === $expected($base) || $check === $expected(2_000_000_000 + $base)) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('20.01.01-001.37', null);
}

public function testChecksCenturyBisMonthsAndSerial(): void
{
    $this->expect('00.01.01-001.05', null);
    $this->expect('85.27.30-033.71', null);
    $this->expect('85.47.30-033.17', null);
    $this->expect('85.00.00-001.38', null);
    $this->expect('85.13.01-001.00', ErrorKind::Date);
    $this->expect('85.07.30-000.61', ErrorKind::Structure);
    $this->expect('85.07.30-033.29', ErrorKind::Checksum);
}
