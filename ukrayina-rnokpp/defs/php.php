// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private static function validateCompact(string $s): ?ErrorKind
{
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // PHP integers are signed, as the first weight is negative.
    $d = self::digitsOf($s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    $sum = self::weightedSum($d, [-1, 5, 7, 9, 4, 6, 10, 5, 7]);
    // The Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo
    // 10 turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return (($sum % 11 + 11) % 11) % 10 === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('300632185', ErrorKind::Length);
    $this->expect('0006321856', ErrorKind::Checksum);
}
