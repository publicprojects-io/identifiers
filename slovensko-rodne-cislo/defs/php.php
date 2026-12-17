// ==== slovensko-rodne-cislo
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    $e = self::checkDigits($s, [9, 10]);
    if ($e !== null) {
        return $e;
    }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    $yy = self::field(substr($s, 0, 2));
    $month = self::field(substr($s, 2, 2));
    $day = self::field(substr($s, 4, 2));
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (strlen($s) === 9 && $yy >= 54) {
        return ErrorKind::Structure;
    }
    // Women have 50 added to the month; remove it.
    if ($month > 50) {
        $month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if ($month > 20) {
        $month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    $year = strlen($s) === 10 && $yy < 54 ? 2000 + $yy : 1900 + $yy;
    // The full date must exist in that year (else Date).
    if (!self::isCalendarDate($year, $month, $day)) {
        return ErrorKind::Date;
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (strlen($s) === 9) {
        return null;
    }
    // Positions 1-9 and the check digit in position 10.
    $first9 = self::number(substr($s, 0, 9));
    $check = self::number(substr($s, 9));
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (self::number($s) % 11 === 0 || ($first9 % 11 === 10 && $check === 0)) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testChecksNineDigitOverflowMonthAndMod11(): void
{
    $this->expect('530101/123', null);
    $this->expect('540101/123', ErrorKind::Structure);
    $this->expect('047101/0012', null);
    $this->expect('800101/0040', null);
    $this->expect('010229/0016', ErrorKind::Date);
    $this->expect('736028/5164', ErrorKind::Checksum);
}
