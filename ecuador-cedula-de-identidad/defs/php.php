// ==== ecuador-cedula-de-identidad
private static function validateCompact(string $s): ?ErrorKind
{
    // A cédula is exactly ten digits.
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    $province = self::field(substr($s, 0, 2));
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!(($province >= 1 && $province <= 24) || $province === 30) || $d[2] > 5) {
        return ErrorKind::Structure;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    $sum = 0;
    for ($i = 0; $i < 9; $i++) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        $product = $d[$i] * ($i % 2 === 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        $sum += $product > 9 ? $product - 9 : $product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - $sum % 10) % 10 === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksProvinceAbroadAndPersonDigit(): void
{
    $this->expect('1710034065', null);
    $this->expect('3010034068', null);
    $this->expect('2510034065', ErrorKind::Structure);
    $this->expect('1760034065', ErrorKind::Structure);
    $this->expect('1710034066', ErrorKind::Checksum);
}
