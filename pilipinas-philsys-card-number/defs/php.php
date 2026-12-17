// ==== pilipinas-philsys-card-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: sixteen digits. No check digit is applied because none is published.
    return self::checkDigits($s, [16]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456789012', ErrorKind::Length);
}
