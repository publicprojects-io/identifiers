// ==== espana-codigo-de-identificacion-fiscal
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Eight digits plus one letter: nine characters (else Length).
    if (strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!self::isDigits(substr($s, 0, 8)) || !self::isUpper($s[8])) {
        return ErrorKind::Structure;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    $table = 'TRWAGMYFPDXBNJZSQVHLCKE';
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    $index = self::number(substr($s, 0, 8)) % 23;
    // Position 9 must be that letter; otherwise Checksum.
    return $table[$index] === $s[8] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('99111222J', null);
    $this->expect('99111222M', ErrorKind::Checksum);
}
