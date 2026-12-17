// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private static function validateCompact(string $s): ?ErrorKind
{
    // A personal identification number (PIN) is fourteen digits.
    $e = self::checkDigits($s, [14]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!in_array($s[0], ['1', '2'], true)) {
        return ErrorKind::Structure;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    $ok = self::isCalendarDate(
        self::field(substr($s, 5, 4)),
        self::field(substr($s, 3, 2)),
        self::field(substr($s, 1, 2))
    );
    return $ok ? null : ErrorKind::Date;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('2150119901001', ErrorKind::Length);
    $this->expect('01501199010012', ErrorKind::Structure);
    $this->expect('23002199010012', ErrorKind::Date);
    $this->expect('12902200050011', null);
}
