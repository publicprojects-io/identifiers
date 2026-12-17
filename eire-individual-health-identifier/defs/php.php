// ==== eire-individual-health-identifier
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return self::checkDigits($s, [10]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456789', ErrorKind::Length);
}
