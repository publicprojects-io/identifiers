// ==== colombia-cedula-de-ciudadania
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return self::checkDigits($s, [6, 7, 8, 9, 10]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('10203040500', ErrorKind::Length);
}
