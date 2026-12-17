// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private static function validateCompact(string $s): ?ErrorKind
{
    // Digits only (else Characters), fourteen of them (else Length).
    $e = self::checkDigits($s, [14]);
    if ($e !== null) {
        return $e;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    return $s[0] >= '1' && $s[0] <= '6' ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('3123456789012', ErrorKind::Length);
    $this->expect('01234567890123', ErrorKind::Structure);
}
