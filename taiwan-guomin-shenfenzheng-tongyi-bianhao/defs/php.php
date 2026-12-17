// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
private static function validateCompact(string $s): ?ErrorKind
{
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // One letter and nine digits: ten characters.
    if (strlen($s) !== 10) {
        return ErrorKind::Length;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!self::isUpper($s[0]) || !in_array($s[1], ['1', '2', '8', '9'], true) || !self::isDigits(substr($s, 1))) {
        return ErrorKind::Structure;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    $letters = 'ABCDEFGHJKLMNPQRSTUVXYWZIO';
    // The two-digit code for the first letter (its index in that order plus 10).
    $position = strpos($letters, $s[0]);
    $code = ($position === false ? 0 : $position) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    $d = self::digitsOf(substr($s, 1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    $sum = intdiv($code, 10) + $code % 10 * 9 + self::weightedSum($d, [8, 7, 6, 5, 4, 3, 2, 1]) + $d[8];
    // The total must be a multiple of 10, else Checksum.
    return $sum % 10 === 0 ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0123456789', ErrorKind::Structure);
    $this->expect('B123456789', ErrorKind::Checksum);
}
