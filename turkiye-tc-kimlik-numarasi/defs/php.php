// ==== turkiye-tc-kimlik-numarasi
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly eleven (else Length).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Numbers are never issued with a leading zero (Structure).
    if ($s[0] === '0') {
        return ErrorKind::Structure;
    }
    // Signed digit values, because the first check subtracts and can go negative.
    $d = self::digitsOf($s);
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    $odd = $d[0] + $d[2] + $d[4] + $d[6] + $d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    $even = $d[1] + $d[3] + $d[5] + $d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if (((($odd * 7 - $even) % 10) + 10) % 10 !== $d[9]) {
        return ErrorKind::Checksum;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    $sum = 0;
    for ($i = 0; $i < 10; $i++) {
        $sum += $d[$i];
    }
    return $sum % 10 === $d[10] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('00000000146', ErrorKind::Structure);
    $this->expect('20000000146', ErrorKind::Checksum);
}
