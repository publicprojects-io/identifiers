// ==== viet-nam-can-cuoc-cong-dan
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: twelve digits. No check digit is applied because none is published.
    return self::checkDigits($s, [12]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('00108012345', ErrorKind::Length);
}
