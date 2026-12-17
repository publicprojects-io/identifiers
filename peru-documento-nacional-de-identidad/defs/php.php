// ==== peru-documento-nacional-de-identidad
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (strlen($s) !== 8 && strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!self::isDigits(substr($s, 0, 8))) {
        return ErrorKind::Characters;
    }
    // Without the optional check character there is nothing more to verify.
    if (strlen($s) === 8) {
        return null;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    $r = self::weightedSum(self::digitsOf(substr($s, 0, 8)), [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    $check = $s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    return '65432110987'[$r] === $check || 'KJIHGFEDCBA'[$r] === $check ? null : ErrorKind::Checksum;
}
// TESTS
public function testAcceptsWithOrWithoutTheCheckCharacter(): void
{
    // The bare eight-digit number has no check to fail.
    $this->expect('10117410', null);
    // The letter form of the check character is accepted (G pairs with digit 2).
    $this->expect('10117410-G', null);
    // A wrong check digit is rejected.
    $this->expect('10117410-3', ErrorKind::Checksum);
}

public function testCoversWorkedCases(): void
{
    $this->expect('1011741020', ErrorKind::Length);
}
