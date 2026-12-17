// ==== portugal-numero-de-identificacao-fiscal
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly nine (else Length).
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    $d = self::digitsOf($s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    $check = 11 - self::weightedSum($d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return ($check >= 10 ? 0 : $check) === $d[8] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksTenAndElevenMapToZero(): void
{
    $this->expect('123456789', null);
    $this->expect('200000080', null);
    $this->expect('200000020', null);
    $this->expect('123456780', ErrorKind::Checksum);
}
