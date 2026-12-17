// ==== bharat-ayushman-bharat-health-account-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: fourteen digits. No check digit is applied because none is published.
    return self::checkDigits($s, [14]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1234567890123', ErrorKind::Length);
}
