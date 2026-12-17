// ==== france-numero-d-identification-au-repertoire
private static function validateCompact(string $s): ?ErrorKind
{
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    $n = strlen($s);
    if ($n === 0) {
        return ErrorKind::Characters;
    }
    for ($i = 0; $i < $n; $i++) {
        $b = ord($s[$i]);
        if (!(($b >= 0x30 && $b <= 0x39) || $b === 0x41 || $b === 0x42)) {
            return ErrorKind::Characters;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if ($n !== 15) {
        return ErrorKind::Length;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    $department = substr($s, 5, 2);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        !self::isDigits(substr($s, 0, 5))
        || !(self::isDigits($department) || $department === '2A' || $department === '2B')
        || !self::isDigits(substr($s, 7))
    ) {
        return ErrorKind::Structure;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    $body = str_replace('2B', '18', str_replace('2A', '19', substr($s, 0, 13)));
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if (97 - self::modulo($body, 97) === self::number(substr($s, 13))) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('A55081416802538', ErrorKind::Structure);
    $this->expect('055081416802538', ErrorKind::Checksum);
}
