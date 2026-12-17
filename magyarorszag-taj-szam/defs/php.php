// ==== magyarorszag-taj-szam
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly nine (else Length).
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    $d = self::digitsOf($s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if (self::weightedSum($d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 === $d[8]) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testChecksAlternatingThreeSevenWeights(): void
{
    $this->expect('111 111 110', null);
    $this->expect('123 456 788', null);
    $this->expect('111 111 111', ErrorKind::Checksum);
}
