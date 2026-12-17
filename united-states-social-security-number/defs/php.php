// ==== united-states-social-security-number
private static function validateCompact(string $s): ?ErrorKind
{
    // An SSN is nine digits.
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // Digits 1-3 are the area number.
    $area = self::field(substr($s, 0, 3));
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if ($area === 0 || $area === 666 || $area >= 900 || substr($s, 3, 2) === '00' || substr($s, 5) === '0000') {
        return ErrorKind::Structure;
    }
    return null;
}
// TESTS
public function testChecksExcludedAreaGroupAndSerial(): void
{
    $this->expect('123-45-6789', null);
    $this->expect('000-45-6789', ErrorKind::Structure);
    $this->expect('666-45-6789', ErrorKind::Structure);
    $this->expect('900-45-6789', ErrorKind::Structure);
    $this->expect('123-00-6789', ErrorKind::Structure);
    $this->expect('123-45-0000', ErrorKind::Structure);
}
