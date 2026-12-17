// ==== united-kingdom-national-insurance-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    $firstOk = static fn (string $c): bool => self::isUpper($c) && strpos('DFIQUV', $c) === false;
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    $shape = $firstOk($s[0])
        && $firstOk($s[1])
        && $s[1] !== 'O'
        && self::isDigits(substr($s, 2, 6))
        && strpos('ABCD', $s[8]) !== false;
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!$shape || in_array(substr($s, 0, 2), ['BG', 'GB', 'KN', 'NK', 'NT', 'TN', 'ZZ'], true)) {
        return ErrorKind::Structure;
    }
    // There is no check digit, so the shape is all that can be verified.
    return null;
}
// TESTS
public function testCoversProseExample(): void
{
    $this->expect('AB123456A', null);
}
