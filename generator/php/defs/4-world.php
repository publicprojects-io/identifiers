<?php
// PHP twins of ../../defs/4-world.rs: one section per Rust section, same order. See ../FORMAT.md.

// ==== al-jazair-al-raqm-al-tarifi-al-watani
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    return self::checkDigits($s, [18]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('10900160123456001', ErrorKind::Length);
}

// ==== al-kuwayt-al-raqm-al-madani
private static function validateCompact(string $s): ?ErrorKind
{
    // A Civil ID number is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if ($d[0] < 2 || $d[0] > 3) {
        return ErrorKind::Structure;
    }
    // Map 2 to 1900 and 3 to 2000.
    $century = 1700 + $d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (
        !self::isCalendarDate(
            $century + self::field(substr($s, 1, 2)),
            self::field(substr($s, 3, 2)),
            self::field(substr($s, 5, 2))
        )
    ) {
        return ErrorKind::Date;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    $check = 11 - self::weightedSum($d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return $check < 10 && $check === $d[11] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('29001150123', ErrorKind::Length);
    $this->expect('190011501239', ErrorKind::Structure);
    $this->expect('290013501239', ErrorKind::Date);
    $this->expect('290011501238', ErrorKind::Checksum);
    $this->expect('290011501247', null);
    $this->expect('000000000027', ErrorKind::Structure);
}

// ==== al-urdun-al-raqm-al-watani
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: ten digits. No check digit is applied because none is published.
    return self::checkDigits($s, [10]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('957101234', ErrorKind::Length);
}

// ==== angola-bilhete-de-identidade
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear once separators are removed.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Nine digits, two characters and three digits make fourteen.
    if (strlen($s) !== 14) {
        return ErrorKind::Length;
    }
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    return self::isDigits(substr($s, 0, 9)) && self::isDigits(substr($s, 11)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('000000000LA00', ErrorKind::Length);
    $this->expect('00000000ALA000', ErrorKind::Structure);
    $this->expect('000000000LA00A', ErrorKind::Structure);
    $this->expect('12345678901000', null);
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // A FIN is exactly seven characters.
    if (strlen($s) !== 7) {
        return ErrorKind::Length;
    }
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    return str_contains($s, 'O') ? ErrorKind::Structure : null;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('5VBK5V', ErrorKind::Length);
    $this->expect('5VBK5VO', ErrorKind::Structure);
    $this->expect('5VBK5V0', null);
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private static function validateCompact(string $s): ?ErrorKind
{
    // A VOEN is ten digits.
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    return in_array($s[9], ['1', '2'], true) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('140005742', ErrorKind::Length);
    $this->expect('1400057423', ErrorKind::Structure);
    $this->expect('1525855852', null);
}

// ==== bharat-ayushman-bharat-health-account-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: fourteen digits. No check digit is applied because none is published.
    return self::checkDigits($s, [14]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1234567890123', ErrorKind::Length);
}

// ==== bharat-permanent-account-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // A PAN is exactly ten characters.
    if (strlen($s) !== 10) {
        return ErrorKind::Length;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(self::isUpper(substr($s, 0, 5)) && self::isDigits(substr($s, 5, 4)) && self::isUpper(substr($s, 9)))) {
        return ErrorKind::Structure;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return str_contains('ABCFGHJLPT', $s[3]) && self::field(substr($s, 5, 4)) !== 0 ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('ABCPE1234', ErrorKind::Length);
    $this->expect('ABCPE12345', ErrorKind::Structure);
    $this->expect('ABCXE1234F', ErrorKind::Structure);
    $this->expect('ABCPE0000F', ErrorKind::Structure);
    $this->expect('ABCCE1234F', null);
}

// ==== kenya-kra-personal-identification-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // A KRA PIN is exactly eleven characters.
    if (strlen($s) !== 11) {
        return ErrorKind::Length;
    }
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    if (in_array($s[0], ['A', 'P'], true) && self::isDigits(substr($s, 1, 9)) && self::isUpper($s[10])) {
        return null;
    }
    return ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('A12345678Z', ErrorKind::Length);
    $this->expect('B123456789Z', ErrorKind::Structure);
    $this->expect('A1234567890', ErrorKind::Structure);
    $this->expect('P051234567Q', null);
}

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private static function validateCompact(string $s): ?ErrorKind
{
    // A personal identification number (PIN) is fourteen digits.
    $e = self::checkDigits($s, [14]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!in_array($s[0], ['1', '2'], true)) {
        return ErrorKind::Structure;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    $ok = self::isCalendarDate(
        self::field(substr($s, 5, 4)),
        self::field(substr($s, 3, 2)),
        self::field(substr($s, 1, 2))
    );
    return $ok ? null : ErrorKind::Date;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('2150119901001', ErrorKind::Length);
    $this->expect('01501199010012', ErrorKind::Structure);
    $this->expect('23002199010012', ErrorKind::Date);
    $this->expect('12902200050011', null);
}

// ==== libya-al-raqm-al-watani
private static function validateCompact(string $s): ?ErrorKind
{
    // A national number is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!in_array($s[0], ['1', '2'], true)) {
        return ErrorKind::Structure;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    $year = self::field(substr($s, 1, 4));
    return $year >= 1900 && $year <= 2099 ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('11980001234', ErrorKind::Length);
    $this->expect('319800012345', ErrorKind::Structure);
    $this->expect('118800012345', ErrorKind::Structure);
    $this->expect('220050012345', null);
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
private static function validateCompact(string $s): ?ErrorKind
{
    // A NUIT is nine digits.
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    $d = self::digitsOf($s);
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    $remainder = self::weightedSum($d, [8, 9, 4, 5, 6, 7, 8, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    $check = $remainder === 10 ? 1 : $remainder;
    return $check === $d[8] ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('12345678', ErrorKind::Length);
    $this->expect('123456784', ErrorKind::Checksum);
    $this->expect('401626638', null);
    $this->expect('100000131', null);
    $this->expect('100000130', ErrorKind::Checksum);
}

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

// ==== pilipinas-philsys-card-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: sixteen digits. No check digit is applied because none is published.
    return self::checkDigits($s, [16]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456789012', ErrorKind::Length);
}

// ==== qatar-al-raqm-al-shakhsi
private static function validateCompact(string $s): ?ErrorKind
{
    // A QID is eleven digits.
    $e = self::checkDigits($s, [11]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    return in_array($s[0], ['2', '3'], true) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('2856341234', ErrorKind::Length);
    $this->expect('18563412345', ErrorKind::Structure);
}

// ==== sakartvelo-piradi-nomeri
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return self::checkDigits($s, [11]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0100101234', ErrorKind::Length);
}

// ==== senegal-carte-d-identite-biometrique-cedeao
private static function validateCompact(string $s): ?ErrorKind
{
    // A card number is seventeen digits.
    $e = self::checkDigits($s, [17]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!in_array($s[0], ['1', '2'], true)) {
        return ErrorKind::Structure;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    $ok = self::isCalendarDate(
        self::field(substr($s, 3, 4)),
        self::field(substr($s, 7, 2)),
        self::field(substr($s, 9, 2))
    );
    return $ok ? null : ErrorKind::Date;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1011980011512345', ErrorKind::Length);
    $this->expect('30119800115123456', ErrorKind::Structure);
    $this->expect('10119800230123456', ErrorKind::Date);
    $this->expect('21420000229000011', null);
}

// ==== senegal-numero-d-identification-national
private static function validateCompact(string $s): ?ErrorKind
{
    // Thirteen digits, or fourteen with the differentiation index.
    $e = self::checkDigits($s, [13, 14]);
    if ($e !== null) {
        return $e;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return in_array($s[0], ['1', '2'], true) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123419850123', ErrorKind::Length);
    $this->expect('3234198501234', ErrorKind::Structure);
    $this->expect('22341985012341', null);
}

// ==== uganda-national-identification-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // A NIN is exactly fourteen characters.
    if (strlen($s) !== 14) {
        return ErrorKind::Length;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    return self::isUpper(substr($s, 0, 2)) && self::isDigits(substr($s, 2, 8)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('CM90123456ABC', ErrorKind::Length);
    $this->expect('C190123456ABCD', ErrorKind::Structure);
    $this->expect('CM9012345AABCD', ErrorKind::Structure);
    $this->expect('CF85012345678X', null);
}

// ==== zambia-national-registration-card-number
private static function validateCompact(string $s): ?ErrorKind
{
    // A National Registration Card number is nine digits once the slashes are removed.
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    return in_array($s[8], ['1', '2', '3'], true) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('12345678', ErrorKind::Length);
    $this->expect('123456/78/4', ErrorKind::Structure);
    $this->expect('479974/11/3', null);
}

// ==== zimbabwe-national-registration-number
private static function validateCompact(string $s): ?ErrorKind
{
    // The check letters in order of remainder, 0 to 22.
    $letters = 'ZABCDEFGHJKLMNPQRSTVWXY';
    // Only digits and upper-case letters may appear once separators are removed.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Two office digits, six or seven serial digits, one letter and two district digits.
    $n = strlen($s);
    if ($n < 11 || $n > 12) {
        return ErrorKind::Length;
    }
    $letter = $s[$n - 3];
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if (!(self::isDigits(substr($s, 0, $n - 3)) && self::isUpper($letter) && self::isDigits(substr($s, $n - 2)))) {
        return ErrorKind::Structure;
    }
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    $index = self::modulo(substr($s, 0, $n - 3), 23);
    return $letters[$index] === $letter ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('63123456B7', ErrorKind::Length);
    $this->expect('63123456778', ErrorKind::Structure);
    $this->expect('63-123456C78', ErrorKind::Checksum);
    $this->expect('70-128273H70', null);
    $this->expect('70-1282730L70', null);
    $this->expect('08-123456S08', null);
}
