// ==== bharat-permanent-account-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // A PAN is exactly ten characters.
    if (strlen($s) !== 10) {
        return ErrorKind::Length;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(self::isUpper(substr($s, 0, 5)) && self::isDigits(substr($s, 5, 4)) && self::isUpper(substr($s, 9)))) {
        return ErrorKind::Structure;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return str_contains('ABCFGHJLPT', $s[3]) && self::field(substr($s, 5, 4)) !== 0 ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('ABCPE1234', ErrorKind::Length);
    $this->expect('ABCPE12345', ErrorKind::Structure);
    $this->expect('ABCXE1234F', ErrorKind::Structure);
    $this->expect('ABCPE0000F', ErrorKind::Structure);
    $this->expect('ABCCE1234F', null);
}
