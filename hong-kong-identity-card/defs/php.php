// ==== hong-kong-identity-card
private static function validateCompact(string $s): ?ErrorKind
{
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    $n = strlen($s);
    // The number of leading letters: one for most cards, two for some later series.
    $letters = 0;
    while ($letters < $n && self::isUpper($s[$letters])) {
        $letters++;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    $shape = $letters >= 1 && $letters <= 2
        && $n === $letters + 7
        && self::isDigits(substr($s, $letters, 6))
        && (self::isDigits($s[$n - 1]) || $s[$n - 1] === 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!$shape) {
        return $n >= 8 && $n <= 9 ? ErrorKind::Structure : ErrorKind::Length;
    }
    // Letter values: A is 10 through Z at 35.
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    $values = [$letters === 1 ? 36 : ord($s[0]) - 0x41 + 10, ord($s[$letters - 1]) - 0x41 + 10];
    // Then the six digits, giving eight values in all.
    $values = array_merge($values, self::digitsOf(substr($s, $letters, 6)));
    // The eight values are weighted 9 down to 2 from the left.
    $sum = self::weightedSum($values, [9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    $value = 11 - $sum % 11;
    $expected = match ($value) {
        11 => '0',
        10 => 'A',
        default => chr(0x30 + $value),
    };
    // The computed character must equal the last character, else Checksum.
    return $expected === $s[$n - 1] ? null : ErrorKind::Checksum;
}

private static function compactUnchecked(string $value): string
{
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return str_replace(['(', ')'], '', self::stripSeparators($value));
}
// TESTS
public function testChecksOneAndTwoLetterPrefixes(): void
{
    $this->expect('A123456(3)', null);
    $this->expect('AB123402(A)', null);
    $this->expect('A123404(0)', null);
    $this->expect('ABC12345(6)', ErrorKind::Structure);
    $this->expect('A123456(B)', ErrorKind::Structure);
    $this->expect('A123456(4)', ErrorKind::Checksum);
}
