// ==== mongol-registriin-dugaar
/**
 * The UTF-8 characters of $s, one string per code point, as Rust's chars yields them; the
 * length of each comes from its lead byte, never running past the end of the string.
 *
 * @return list<string>
 */
private static function utf8Chars(string $s): array
{
    $chars = [];
    $n = strlen($s);
    $i = 0;
    while ($i < $n) {
        $b = ord($s[$i]);
        $len = $b < 0x80 ? 1 : ($b < 0xE0 ? 2 : ($b < 0xF0 ? 3 : 4));
        $chars[] = substr($s, $i, $len);
        $i += $len;
    }
    return $chars;
}

private static function validateCompact(string $s): ?ErrorKind
{
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    $letters = self::utf8Chars('АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ');
    $letter = static fn (string $c): bool => in_array($c, $letters, true);
    $digit = static fn (string $c): bool => strlen($c) === 1 && ord($c) >= 0x30 && ord($c) <= 0x39;
    $chars = self::utf8Chars($s);
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if (count($chars) === 0) {
        return ErrorKind::Characters;
    }
    foreach ($chars as $c) {
        if (!($digit($c) || $letter($c))) {
            return ErrorKind::Characters;
        }
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (count($chars) !== 10) {
        return ErrorKind::Length;
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if (!($letter($chars[0]) && $letter($chars[1]))) {
        return ErrorKind::Structure;
    }
    for ($i = 2; $i < 10; $i++) {
        if (!$digit($chars[$i])) {
            return ErrorKind::Structure;
        }
    }
    // The eight digits, now ASCII, so byte positions are character positions.
    $d = implode('', array_slice($chars, 2));
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    $month = self::field(substr($d, 2, 2));
    if ($month > 20) {
        $year = 2000 + self::field(substr($d, 0, 2));
        $month -= 20;
    } else {
        $year = 1900 + self::field(substr($d, 0, 2));
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    return self::isCalendarDate($year, $month, self::field(substr($d, 4, 2))) ? null : ErrorKind::Date;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('УБ9001011', ErrorKind::Length);
    $this->expect('У190010112', ErrorKind::Structure);
    $this->expect('УБ90130112', ErrorKind::Date);
    $this->expect('ӨҮ02270934', null);
    $this->expect('уб90010112', ErrorKind::Characters);
    $this->expect('UB90010112', ErrorKind::Characters);
}
