// ==== qatar-al-raqm-al-shakhsi
private static function validateCompact(string $s): ?ErrorKind
{
    // A QID is eleven digits.
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    return in_array($s[0], ['2', '3'], true) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('2856341234', ErrorKind::Length);
    $this->expect('18563412345', ErrorKind::Structure);
}
