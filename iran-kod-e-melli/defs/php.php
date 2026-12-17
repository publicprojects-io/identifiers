// ==== iran-kod-e-melli
private static function validateCompact(string $s): ?ErrorKind
{
    // A national code is ten digits (the first three identify the issuing office).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if (str_repeat($s[0], 10) === $s) {
        return ErrorKind::Structure;
    }
    $d = self::digitsOf($s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    $remainder = self::weightedSum($d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    $check = $remainder < 2 ? $remainder : 11 - $remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return $check === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksRepeatedDigitsAndLowRemainders(): void
{
    $this->expect('0499370899', null);
    $this->expect('0499370090', null);
    $this->expect('0499370041', null);
    $this->expect('1111111111', ErrorKind::Structure);
    $this->expect('0499370890', ErrorKind::Checksum);
}
