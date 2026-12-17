// ==== ellada-dematerialised-securities-system
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: ten digits. No check digit is applied because none is published.
    return self::checkDigits($s, [10]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456789', ErrorKind::Length);
}
