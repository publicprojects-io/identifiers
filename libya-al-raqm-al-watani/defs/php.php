// ==== libya-al-raqm-al-watani
private static function validateCompact(string $s): ?ErrorKind
{
    // A national number is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!in_array($s[0], ['1', '2'], true)) {
        return ErrorKind::Structure;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    $year = self::field(substr($s, 1, 4));
    return $year >= 1900 && $year <= 2099 ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('11980001234', ErrorKind::Length);
    $this->expect('319800012345', ErrorKind::Structure);
    $this->expect('118800012345', ErrorKind::Structure);
    $this->expect('220050012345', null);
}
