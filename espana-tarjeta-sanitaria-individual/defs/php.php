// ==== espana-tarjeta-sanitaria-individual
private static function validateCompact(string $s): ?ErrorKind
{
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return strlen($s) >= 8 && strlen($s) <= 16 ? null : ErrorKind::Length;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('00000000000000000000', ErrorKind::Length);
}
