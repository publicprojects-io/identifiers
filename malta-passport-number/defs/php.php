// ==== malta-passport-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: seven digits. No check digit is applied because none is published.
    return self::checkDigits($s, [7]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456', ErrorKind::Length);
}
