// ==== costa-rica-cedula-de-identidad
private static function validateCompact(string $s): ?ErrorKind
{
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    $e = self::checkDigits($s, [9, 10]);
    if ($e !== null) {
        return $e;
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    if (strlen($s) === 10) {
        if ($s[0] !== '0') {
            return ErrorKind::Structure;
        }
        $s = substr($s, 1);
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    return $s[0] === '0' ? ErrorKind::Structure : null;
}

/**
 * Reads the dashed form P-TTTT-AAAA part by part, zero-padding the volume and entry; any other
 * form only loses its separators.
 */
private static function compactUnchecked(string $value): string
{
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    $parts = explode('-', self::trimWhiteSpace($value));
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (count($parts) === 3 && self::isDigits($parts[0]) && self::isDigits($parts[1]) && self::isDigits($parts[2])
        && strlen($parts[0]) === 1 && strlen($parts[1]) <= 4 && strlen($parts[2]) <= 4) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return $parts[0] . str_pad($parts[1], 4, '0', STR_PAD_LEFT) . str_pad($parts[2], 4, '0', STR_PAD_LEFT);
    }
    // Any other written form: just remove separators and let validateCompact judge it.
    return self::stripSeparators($value);
}

/**
 * The value without leading and trailing white space, as Rust's str trim removes it: the
 * Unicode White_Space set, matched as whole UTF-8 sequences.
 */
private static function trimWhiteSpace(string $value): string
{
    $spaces = [
        "\t", "\n", "\u{b}", "\u{c}", "\r", ' ', "\u{85}", "\u{a0}", "\u{1680}",
        "\u{2000}", "\u{2001}", "\u{2002}", "\u{2003}", "\u{2004}", "\u{2005}", "\u{2006}",
        "\u{2007}", "\u{2008}", "\u{2009}", "\u{200a}", "\u{2028}", "\u{2029}", "\u{202f}",
        "\u{205f}", "\u{3000}",
    ];
    // Remove one white-space character at a time from the front, then from the back.
    do {
        $before = $value;
        foreach ($spaces as $space) {
            if (str_starts_with($value, $space)) {
                $value = substr($value, strlen($space));
            }
        }
    } while ($value !== $before);
    do {
        $before = $value;
        foreach ($spaces as $space) {
            if (str_ends_with($value, $space)) {
                $value = substr($value, 0, -strlen($space));
            }
        }
    } while ($value !== $before);
    return $value;
}
// TESTS
public function testReadsTheDashedForm(): void
{
    // The dashed form with short parts is zero-padded to nine digits.
    self::assertSame('106130584', Identifier::compact('1-613-584'));
    // That padded form is then accepted.
    $this->expect('1-613-584', null);
    // Unicode White_Space is trimmed; U+001C and overlong UTF-8 are not.
    self::assertSame('106130584', Identifier::compact("\u{a0}1-613-584\u{3000}"));
    $this->expect("\u{a0}1-613-584\u{3000}", null);
    $this->expect("\u{1c}1-613-584", ErrorKind::Characters);
    $this->expect("\xc0\xa01-613-584", ErrorKind::Characters);
    // The ten-digit form with a leading zero is accepted.
    $this->expect('0106130584', null);
    // After the leading zero is dropped, province 0 remains, which does not exist.
    $this->expect('0006130584', ErrorKind::Structure);
}

public function testCoversWorkedCases(): void
{
    $this->expect('10613058', ErrorKind::Length);
}
