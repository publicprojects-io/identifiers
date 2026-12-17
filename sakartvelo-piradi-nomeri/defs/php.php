// ==== sakartvelo-piradi-nomeri
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return self::checkDigits($s, [11]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0100101234', ErrorKind::Length);
}
