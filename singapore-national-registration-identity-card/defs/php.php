// ==== singapore-national-registration-identity-card
private static function validateCompact(string $s): ?ErrorKind
{
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!in_array($s[0], ['S', 'T', 'F', 'G'], true) || !self::isDigits(substr($s, 1, 7)) || !self::isUpper($s[8])) {
        return ErrorKind::Structure;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    $offset = $s[0] === 'T' || $s[0] === 'G' ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    $sum = self::weightedSum(self::digitsOf(substr($s, 1, 7)), [2, 7, 6, 5, 4, 3, 2]) + $offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    $table = $s[0] === 'S' || $s[0] === 'T' ? 'JZIHGFEDCBA' : 'XWUTRQPNMLK';
    // The looked-up letter must equal the ninth character, else Checksum.
    return $table[$sum % 11] === $s[8] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('S1234567', ErrorKind::Length);
    $this->expect('01234567D', ErrorKind::Structure);
    $this->expect('F1234567D', ErrorKind::Checksum);
}
