// ==== uganda-national-identification-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // A NIN is exactly fourteen characters.
    if (strlen($s) !== 14) {
        return ErrorKind::Length;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    return self::isUpper(substr($s, 0, 2)) && self::isDigits(substr($s, 2, 8)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('CM90123456ABC', ErrorKind::Length);
    $this->expect('C190123456ABCD', ErrorKind::Structure);
    $this->expect('CM9012345AABCD', ErrorKind::Structure);
    $this->expect('CF85012345678X', null);
}
