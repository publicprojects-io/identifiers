// ==== italia-codice-fiscale
private static function validateCompact(string $s): ?ErrorKind
{
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    $omocodia = 'LMNPQRSTUV';
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    $months = 'ABCDEHLMPRST';
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    $odd = [
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    ];
    // Only digits and upper-case letters may appear (else Characters).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Always sixteen characters (else Length).
    if (strlen($s) !== 16) {
        return ErrorKind::Length;
    }
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    $numeric = static fn (string $c): bool => self::isDigits($c) || strpos($omocodia, $c) !== false;
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    $shape = self::isUpper(substr($s, 0, 6))
        && $numeric($s[6])
        && $numeric($s[7])
        && self::isUpper($s[8])
        && $numeric($s[9])
        && $numeric($s[10])
        && self::isUpper($s[11])
        && $numeric($s[12]) && $numeric($s[13]) && $numeric($s[14])
        && self::isUpper($s[15]);
    if (!$shape) {
        return ErrorKind::Structure;
    }
    // Read a numeric position back as its digit, undoing any omocodia replacement. The
    // position is always below 10, so the fallback to 0 is never used.
    $digit = static function (string $c) use ($omocodia): int {
        $i = strpos($omocodia, $c);
        return $i !== false ? $i : ord($c) - 0x30;
    };
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    $month = strpos($months, $s[8]);
    if ($month === false) {
        return ErrorKind::Date;
    }
    // Positions 10-11 are the day of birth.
    $day = $digit($s[9]) * 10 + $digit($s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if ($day > 40) {
        $day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!self::isMonthDay($month + 1, $day)) {
        return ErrorKind::Date;
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    $sum = 0;
    for ($i = 0; $i < 15; $i++) {
        $c = ord($s[$i]);
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        $value = $c <= 0x39 ? $c - 0x30 : $c - 0x41;
        $sum += $i % 2 === 0 ? $odd[$value] : $value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return ord($s[15]) - 0x41 === $sum % 26 ? null : ErrorKind::Checksum;
}
private static function compactUnchecked(string $value): string
{
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return str_replace(' ', '', $value);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('RSSMRA62B25E205I', null);
    $this->expect('RSSMRA62B25E205Y', ErrorKind::Checksum);
}

public function testChecksFemaleDayAndOmocodia(): void
{
    $this->expect('RSSMRA85T50A562W', null);
    $this->expect('RSSMRA85T10A56NH', null);
    $this->expect('RSSMRA85G10A562S', ErrorKind::Date);
    $this->expect('RSSMRA85B70A562S', ErrorKind::Date);
    $this->expect('RSSMRA85T101562S', ErrorKind::Structure);
}
