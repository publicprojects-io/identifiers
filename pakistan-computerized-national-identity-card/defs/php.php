// ==== pakistan-computerized-national-identity-card
private static function validateCompact(string $s): ?ErrorKind
{
    // Digits only (else Characters), thirteen of them (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    return $s[0] >= '1' && $s[0] <= '7' ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('352021234567', ErrorKind::Length);
    $this->expect('0520212345671', ErrorKind::Structure);
}
