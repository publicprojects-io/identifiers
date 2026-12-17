// ==== senegal-carte-d-identite-biometrique-cedeao
private static function validateCompact(string $s): ?ErrorKind
{
    // A card number is seventeen digits.
    $e = self::checkDigits($s, [17]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!in_array($s[0], ['1', '2'], true)) {
        return ErrorKind::Structure;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    $ok = self::isCalendarDate(
        self::field(substr($s, 3, 4)),
        self::field(substr($s, 7, 2)),
        self::field(substr($s, 9, 2))
    );
    return $ok ? null : ErrorKind::Date;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1011980011512345', ErrorKind::Length);
    $this->expect('30119800115123456', ErrorKind::Structure);
    $this->expect('10119800230123456', ErrorKind::Date);
    $this->expect('21420000229000011', null);
}
