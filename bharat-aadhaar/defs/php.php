// ==== bharat-aadhaar
private static function validateCompact(string $s): ?ErrorKind
{
    // An Aadhaar number is always twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if ($s[0] === '0' || $s[0] === '1') {
        return ErrorKind::Structure;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return self::verhoeffValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testRejectsALeadingOneAndAWrongCheck(): void
{
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    $this->expect('1341 2341 2346', ErrorKind::Structure);
    // The example number with its last digit changed fails the Verhoeff check.
    $this->expect('2341 2341 2345', ErrorKind::Checksum);
}
