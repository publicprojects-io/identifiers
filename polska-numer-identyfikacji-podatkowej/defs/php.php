// ==== polska-numer-identyfikacji-podatkowej
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly ten (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    $d = self::digitsOf($s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    $remainder = self::weightedSum($d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return $remainder !== 10 && $remainder === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0234563218', ErrorKind::Checksum);
}
