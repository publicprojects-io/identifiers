// ==== argentina-codigo-unico-de-identificacion-laboral
private static function validateCompact(string $s): ?ErrorKind
{
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!in_array(substr($s, 0, 2), ['20', '23', '24', '27', '30', '33', '34'], true)) {
        return ErrorKind::Structure;
    }
    $d = self::digitsOf($s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    $check = 11 - self::weightedSum($d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    if ($check === 11) {
        $check = 0;
    }
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return $check !== 10 && $check === $d[10] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('2012345678', ErrorKind::Length);
    $this->expect('00123456786', ErrorKind::Structure);
    $this->expect('30123456786', ErrorKind::Checksum);
}
