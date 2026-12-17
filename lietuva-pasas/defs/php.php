// ==== lietuva-pasas
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: eight digits. No check digit is applied because none is published.
    return self::checkDigits($s, [8]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1234567', ErrorKind::Length);
}
