<?php
// PHP twins of ../../defs/3-format.rs: one section per Rust section, same order. See ../FORMAT.md.

// ==== aotearoa-national-health-index
private static function validateCompact(string $s): ?ErrorKind
{
    // The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
    // A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
    $letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    // Anything other than digits and upper-case letters is a Characters error.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Both formats are exactly seven characters long; anything else is a Length error.
    if (strlen($s) !== 7) {
        return ErrorKind::Length;
    }
    // True when the byte is one of the 24 NHI letters (so I and O are rejected).
    $letter = static fn (string $c): bool => str_contains($letters, $c);
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if (!($letter($s[0]) && $letter($s[1]) && $letter($s[2]) && self::isDigits(substr($s, 3, 2)))) {
        return ErrorKind::Structure;
    }
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if ($letter($s[5]) && $letter($s[6])) {
        return null;
    }
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if (!self::isDigits(substr($s, 5, 2))) {
        return ErrorKind::Structure;
    }
    // Value of one character: a letter is its 1-based position in the alphabet, a digit its
    // face value. Only letters and digits can reach here.
    $values = [];
    for ($i = 0; $i < 6; $i++) {
        $position = strpos($letters, $s[$i]);
        $values[] = $position === false ? ord($s[$i]) - 0x30 : $position + 1;
    }
    // Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    $remainder = self::weightedSum($values, [7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if ($remainder === 0) {
        return ErrorKind::Checksum;
    }
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    return (11 - $remainder) % 10 === ord($s[6]) - 0x30 ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksTheOriginalFormat(): void
{
    // A valid original-format number whose check digit matches.
    $this->expect('ZZZ0024', null);
    // Another valid number with ordinary letters, from the published test range.
    $this->expect('ABC1235', null);
    // The same payload as a valid number with a wrong final digit fails the check.
    $this->expect('ZZZ0017', ErrorKind::Checksum);
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    $this->expect('ZZI0016', ErrorKind::Structure);
    // Lower-case letters are not accepted.
    $this->expect('zzz0016', ErrorKind::Characters);
}

public function testAcceptsTheNewFormatShape(): void
{
    // AAANNAX: the new format is accepted on shape alone.
    $this->expect('ABC12DV', null);
    // A letter then a digit at the end fits neither format.
    $this->expect('ABC12D1', ErrorKind::Structure);
    // The letter O is excluded from the alphabet in the new format too.
    $this->expect('ABC12OV', ErrorKind::Structure);
}

public function testCoversWorkedCases(): void
{
    $this->expect('ZZZ001', ErrorKind::Length);
}

// ==== brasil-cartao-nacional-de-saude
private static function validateCompact(string $s): ?ErrorKind
{
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    $e = self::checkDigits($s, [15]);
    if ($e !== null) {
        return $e;
    }
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    if (!in_array($s[0], ['1', '2', '7', '8', '9'], true)) {
        return ErrorKind::Structure;
    }
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    $weights = range(15, 1);
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    return self::weightedSum(self::digitsOf($s), $weights) % 11 === 0 ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksTheWeightedSum(): void
{
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    $this->expect('700000000000006', ErrorKind::Checksum);
    // A leading 3 is not a card type that is issued.
    $this->expect('300000000000005', ErrorKind::Structure);
}

public function testCoversWorkedCases(): void
{
    $this->expect('70000000000000', ErrorKind::Length);
}

// ==== cesko-cestovni-pas
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return self::checkDigits($s, [8, 9]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1234567', ErrorKind::Length);
}

// ==== kypros-national-passport-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    if ($s[0] === 'E') {
        $ok = strlen($s) === 7;
    } elseif ($s[0] === 'K') {
        $ok = strlen($s) === 9;
    } else {
        return ErrorKind::Structure;
    }
    // A known series letter with the other series' length (or any other length) is Length.
    if (!$ok) {
        return ErrorKind::Length;
    }
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    return self::isDigits(substr($s, 1)) ? null : ErrorKind::Structure;
}
// TESTS
public function testAcceptsBothGenerations(): void
{
    // An older E-series passport number of seven characters.
    $this->expect('E123456', null);
    // An E-series number with the K-series length is rejected on length.
    $this->expect('E12345678', ErrorKind::Length);
    // X is not a passport series letter.
    $this->expect('X1234567', ErrorKind::Structure);
}

// ==== ellada-dematerialised-securities-system
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: ten digits. No check digit is applied because none is published.
    return self::checkDigits($s, [10]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456789', ErrorKind::Length);
}

// ==== espana-tarjeta-sanitaria-individual
private static function validateCompact(string $s): ?ErrorKind
{
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return strlen($s) >= 8 && strlen($s) <= 16 ? null : ErrorKind::Length;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('00000000000000000000', ErrorKind::Length);
}

// ==== eire-individual-health-identifier
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return self::checkDigits($s, [10]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456789', ErrorKind::Length);
}

// ==== liechtenstein-national-identity-card-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    return self::lettersThenDigits($s, 2, 8) === null ? null : self::lettersThenDigits($s, 2, 9);
}

/**
 * Checks that $s is exactly $letters upper-case letters followed by $digits digits: a
 * non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
 * and letters and digits in the wrong places are Structure.
 */
private static function lettersThenDigits(string $s, int $letters, int $digits): ?ErrorKind
{
    // Reject anything outside digits and upper-case letters first.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // The total length is fixed by the layout.
    if (strlen($s) !== $letters + $digits) {
        return ErrorKind::Length;
    }
    // The prefix must be all letters and the rest all digits.
    return self::isUpper(substr($s, 0, $letters)) && self::isDigits(substr($s, $letters)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('ID0221435860', ErrorKind::Length);
    $this->expect('0D022143586', ErrorKind::Structure);
}

// ==== liechtenstein-passport-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    return self::lettersThenDigits($s, 1, 5);
}

/**
 * Checks that $s is exactly $letters upper-case letters followed by $digits digits: a
 * non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
 * and letters and digits in the wrong places are Structure.
 */
private static function lettersThenDigits(string $s, int $letters, int $digits): ?ErrorKind
{
    // Reject anything outside digits and upper-case letters first.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // The total length is fixed by the layout.
    if (strlen($s) !== $letters + $digits) {
        return ErrorKind::Length;
    }
    // The prefix must be all letters and the rest all digits.
    return self::isUpper(substr($s, 0, $letters)) && self::isDigits(substr($s, $letters)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('R0053', ErrorKind::Length);
    $this->expect('000536', ErrorKind::Structure);
}

// ==== portugal-passaporte
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    return self::lettersThenDigits($s, 1, 6);
}

/**
 * Checks that $s is exactly $letters upper-case letters followed by $digits digits: a
 * non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
 * and letters and digits in the wrong places are Structure.
 */
private static function lettersThenDigits(string $s, int $letters, int $digits): ?ErrorKind
{
    // Reject anything outside digits and upper-case letters first.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // The total length is fixed by the layout.
    if (strlen($s) !== $letters + $digits) {
        return ErrorKind::Length;
    }
    // The prefix must be all letters and the rest all digits.
    return self::isUpper(substr($s, 0, $letters)) && self::isDigits(substr($s, $letters)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('C12345', ErrorKind::Length);
    $this->expect('0123456', ErrorKind::Structure);
}

// ==== romania-pasaport
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    return self::lettersThenDigits($s, 2, 6);
}

/**
 * Checks that $s is exactly $letters upper-case letters followed by $digits digits: a
 * non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
 * and letters and digits in the wrong places are Structure.
 */
private static function lettersThenDigits(string $s, int $letters, int $digits): ?ErrorKind
{
    // Reject anything outside digits and upper-case letters first.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // The total length is fixed by the layout.
    if (strlen($s) !== $letters + $digits) {
        return ErrorKind::Length;
    }
    // The prefix must be all letters and the rest all digits.
    return self::isUpper(substr($s, 0, $letters)) && self::isDigits(substr($s, $letters)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('AB12345', ErrorKind::Length);
    $this->expect('0B123456', ErrorKind::Structure);
}

// ==== slovensko-pas
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    return self::lettersThenDigits($s, 2, 7);
}

/**
 * Checks that $s is exactly $letters upper-case letters followed by $digits digits: a
 * non-alphanumeric or lower-case character is Characters, the wrong total length is Length,
 * and letters and digits in the wrong places are Structure.
 */
private static function lettersThenDigits(string $s, int $letters, int $digits): ?ErrorKind
{
    // Reject anything outside digits and upper-case letters first.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // The total length is fixed by the layout.
    if (strlen($s) !== $letters + $digits) {
        return ErrorKind::Length;
    }
    // The prefix must be all letters and the rest all digits.
    return self::isUpper(substr($s, 0, $letters)) && self::isDigits(substr($s, $letters)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('AB123456', ErrorKind::Length);
    $this->expect('0B1234567', ErrorKind::Structure);
}

// ==== lietuva-pasas
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: eight digits. No check digit is applied because none is published.
    return self::checkDigits($s, [8]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1234567', ErrorKind::Length);
}

// ==== malta-national-identification-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Seven digits plus one suffix letter make eight characters.
    if (strlen($s) !== 8) {
        return ErrorKind::Length;
    }
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    return self::isDigits(substr($s, 0, 7)) && str_contains('ABGHLMPZ', $s[7]) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('0123456', ErrorKind::Length);
    $this->expect('A123456M', ErrorKind::Structure);
}

// ==== malta-passport-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: seven digits. No check digit is applied because none is published.
    return self::checkDigits($s, [7]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456', ErrorKind::Length);
}

// ==== nederland-paspoort-nummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Dutch passports and identity cards share one document-number layout.
    return self::dutchDocumentNumber($s);
}

/**
 * Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
 * Characters or Length), two letters first, a digit last, and no letter O anywhere (else
 * Structure). No check digit is published, so none is applied.
 */
private static function dutchDocumentNumber(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // The document number is always nine characters.
    if (strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    $shape = self::isUpper(substr($s, 0, 2)) && self::isDigits($s[8]) && !str_contains($s, 'O');
    // Any deviation from that layout is a Structure error.
    return $shape ? null : ErrorKind::Structure;
}
// TESTS
public function testRejectsTheLetterO(): void
{
    // The letter O is never used in a document number.
    $this->expect('SPOCI2014', ErrorKind::Structure);
    // The second character must be a letter, not a digit.
    $this->expect('S1ECI2014', ErrorKind::Structure);
    // The last character must be a digit.
    $this->expect('SPECI201X', ErrorKind::Structure);
}

public function testCoversWorkedCases(): void
{
    $this->expect('SPECI201', ErrorKind::Length);
}

// ==== nederland-identiteitskaart-nummer
private static function validateCompact(string $s): ?ErrorKind
{
    // Identity cards use the same document-number layout as Dutch passports.
    return self::dutchDocumentNumber($s);
}

/**
 * Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
 * Characters or Length), two letters first, a digit last, and no letter O anywhere (else
 * Structure). No check digit is published, so none is applied.
 */
private static function dutchDocumentNumber(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // The document number is always nine characters.
    if (strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    $shape = self::isUpper(substr($s, 0, 2)) && self::isDigits($s[8]) && !str_contains($s, 'O');
    // Any deviation from that layout is a Structure error.
    return $shape ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('IZR12345', ErrorKind::Length);
    $this->expect('0ZR123456', ErrorKind::Structure);
}

// ==== pilipinas-philhealth-identification-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return self::checkDigits($s, [12]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('12345678901', ErrorKind::Length);
}

// ==== hanguk-jumin-deungnok-beonho
private static function validateCompact(string $s): ?ErrorKind
{
    // Digits only (else Characters), thirteen of them (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    $century = match ($s[6]) {
        '9', '0' => 1800,
        '1', '2', '5', '6' => 1900,
        default => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (self::isCalendarDate($century + self::field(substr($s, 0, 2)), self::field(substr($s, 2, 2)), self::field(substr($s, 4, 2)))) {
        return null;
    }
    return ErrorKind::Date;
}
// TESTS
public function testUsesTheCenturyDigit(): void
{
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    $this->expect('000229-3000000', null);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    $this->expect('000229-1000000', ErrorKind::Date);
}

public function testCoversWorkedCases(): void
{
    $this->expect('800101123456', ErrorKind::Length);
}

// ==== misr-al-raqm-al-qawmi
private static function validateCompact(string $s): ?ErrorKind
{
    // Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    // Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    // governorates, and 88 for people born abroad.
    $governorates = [
        1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
        33, 34, 35, 88,
    ];
    // Digits only (else Characters), fourteen of them (else Length).
    $e = self::checkDigits($s, [14]);
    if ($e !== null) {
        return $e;
    }
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    if ($s[0] === '2') {
        $century = 1900;
    } elseif ($s[0] === '3') {
        $century = 2000;
    } else {
        return ErrorKind::Structure;
    }
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if (!self::isCalendarDate($century + self::field(substr($s, 1, 2)), self::field(substr($s, 3, 2)), self::field(substr($s, 5, 2)))) {
        return ErrorKind::Date;
    }
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    return in_array(self::field(substr($s, 7, 2)), $governorates, true) ? null : ErrorKind::Structure;
}
// TESTS
public function testChecksCenturyDateAndGovernorate(): void
{
    // Century digit 1 is not issued.
    $this->expect('19001011234567', ErrorKind::Structure);
    // 30 February 1990 is not a real date.
    $this->expect('29002301234567', ErrorKind::Date);
    // Governorate 99 does not exist.
    $this->expect('29001019934567', ErrorKind::Structure);
}

public function testCoversWorkedCases(): void
{
    $this->expect('2900101123456', ErrorKind::Length);
}

// ==== viet-nam-can-cuoc-cong-dan
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: twelve digits. No check digit is applied because none is published.
    return self::checkDigits($s, [12]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('00108012345', ErrorKind::Length);
}

// ==== pakistan-computerized-national-identity-card
private static function validateCompact(string $s): ?ErrorKind
{
    // Digits only (else Characters), thirteen of them (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    return $s[0] >= '1' && $s[0] <= '7' ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('352021234567', ErrorKind::Length);
    $this->expect('0520212345671', ErrorKind::Structure);
}

// ==== colombia-cedula-de-ciudadania
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return self::checkDigits($s, [6, 7, 8, 9, 10]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('10203040500', ErrorKind::Length);
}

// ==== nigeria-national-identification-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: eleven digits. No check digit is applied because none is published.
    return self::checkDigits($s, [11]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('1234567890', ErrorKind::Length);
}

// ==== peru-documento-nacional-de-identidad
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (strlen($s) !== 8 && strlen($s) !== 9) {
        return ErrorKind::Length;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!self::isDigits(substr($s, 0, 8))) {
        return ErrorKind::Characters;
    }
    // Without the optional check character there is nothing more to verify.
    if (strlen($s) === 8) {
        return null;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    $r = self::weightedSum(self::digitsOf(substr($s, 0, 8)), [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    $check = $s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    return '65432110987'[$r] === $check || 'KJIHGFEDCBA'[$r] === $check ? null : ErrorKind::Checksum;
}
// TESTS
public function testAcceptsWithOrWithoutTheCheckCharacter(): void
{
    // The bare eight-digit number has no check to fail.
    $this->expect('10117410', null);
    // The letter form of the check character is accepted (G pairs with digit 2).
    $this->expect('10117410-G', null);
    // A wrong check digit is rejected.
    $this->expect('10117410-3', ErrorKind::Checksum);
}

public function testCoversWorkedCases(): void
{
    $this->expect('1011741020', ErrorKind::Length);
}

// ==== republica-dominicana-cedula-de-identidad-y-electoral
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return self::checkDigits($s, [11]);
}

/**
 * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning, not
 * a rejection: a few early numbers fail it and are still valid.
 *
 * ```php
 * RepublicaDominicanaCedulaDeIdentidadYElectoral::luhnCheckPasses('001-1391820-5'); // true
 * ```
 *
 * @param string $value the cédula as typed or stored, with or without separators
 */
public static function luhnCheckPasses(string $value): bool
{
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return self::luhnValid(self::compactUnchecked($value));
}
// TESTS
public function testLuhnIsAdvisory(): void
{
    // A number failing Luhn is still accepted by validate.
    $this->expect('001-1391820-4', null);
    // The advisory check reports the Luhn failure.
    self::assertFalse(Identifier::luhnCheckPasses('001-1391820-4'));
    // The documented example passes, while empty or non-digit strings fail.
    self::assertTrue(Identifier::luhnCheckPasses('001-1391820-5'));
    self::assertFalse(Identifier::luhnCheckPasses(''));
    self::assertFalse(Identifier::luhnCheckPasses('001-1391820-A'));
}

public function testCoversWorkedCases(): void
{
    $this->expect('0011391820', ErrorKind::Length);
}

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

// ==== guatemala-codigo-unico-de-identificacion
private static function validateCompact(string $s): ?ErrorKind
{
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    $municipalities = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    $department = self::field(substr($s, 9, 2));
    $municipality = self::field(substr($s, 11, 2));
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if ($department < 1 || $department > count($municipalities)) {
        return ErrorKind::Structure;
    }
    $count = $municipalities[$department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    return $municipality >= 1 && $municipality <= $count ? null : ErrorKind::Structure;
}
// TESTS
public function testChecksDepartmentAndMunicipality(): void
{
    // Department 23 does not exist.
    $this->expect('2643138602301', ErrorKind::Structure);
    // Department 01 has only 17 municipalities, so 18 is out of range.
    $this->expect('2643138600118', ErrorKind::Structure);
    // Municipality 17, the last one in department 01, is accepted.
    $this->expect('2643138600117', null);
}

public function testCoversWorkedCases(): void
{
    $this->expect('264313860010', ErrorKind::Length);
}

// ==== mauritius-national-identity-card-number
private static function validateCompact(string $s): ?ErrorKind
{
    // The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
    // Only the first 17 entries (0-9, A-G) can appear as a check character.
    $alphabet = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    // Only digits and upper-case letters may appear.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if (strlen($s) !== 14) {
        return ErrorKind::Length;
    }
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    if (!self::isUpper($s[0]) || !self::isDigits(substr($s, 1, 12))) {
        return ErrorKind::Structure;
    }
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if (!self::isMonthDay(self::field(substr($s, 3, 2)), self::field(substr($s, 1, 2)))) {
        return ErrorKind::Date;
    }
    // Value of a character: its index in the alphabet (always found, since s is upper alnum).
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    $sum = 0;
    for ($i = 0; $i < 13; $i++) {
        $position = strpos($alphabet, $s[$i]);
        $sum += ($position === false ? 0 : $position) * (14 - $i);
    }
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    $index = (17 - $sum % 17) % 17;
    // The last character (position 13) must be the alphabet's character at index, else a
    // Checksum error.
    return $alphabet[$index] === $s[13] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksDateAndCheckCharacter(): void
{
    // A wrong check character is rejected.
    $this->expect('J0101801234566', ErrorKind::Checksum);
    // Day 32 is not a real day of the month.
    $this->expect('J3201801234565', ErrorKind::Date);
}

public function testCoversWorkedCases(): void
{
    $this->expect('J010180123456', ErrorKind::Length);
    $this->expect('00101801234565', ErrorKind::Structure);
}

// ==== ghana-card-personal-identification-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if (strlen($s) < 12 || strlen($s) > 14) {
        return ErrorKind::Length;
    }
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    return self::isUpper(substr($s, 0, 3)) && self::isDigits(substr($s, 3, -1)) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('00000000000000000000', ErrorKind::Length);
    $this->expect('0HA1234567891', ErrorKind::Structure);
}

// ==== ityopya-fayda-identification-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: twelve digits. No check digit is applied because none is published.
    return self::checkDigits($s, [12]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('12345678901', ErrorKind::Length);
}

// ==== bangladesh-national-identity-card
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    return self::checkDigits($s, [10, 13, 17]);
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('123456789', ErrorKind::Length);
}

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private static function validateCompact(string $s): ?ErrorKind
{
    // Digits only (else Characters), fourteen of them (else Length).
    $e = self::checkDigits($s, [14]);
    if ($e !== null) {
        return $e;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    return $s[0] >= '1' && $s[0] <= '6' ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('3123456789012', ErrorKind::Length);
    $this->expect('01234567890123', ErrorKind::Structure);
}

// ==== sri-lanka-national-identity-card
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if (!self::isUpperAlnum($s)) {
        return ErrorKind::Characters;
    }
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    $n = strlen($s);
    if ($n === 10 && self::isDigits(substr($s, 0, 9)) && ($s[9] === 'V' || $s[9] === 'X')) {
        $day = self::field(substr($s, 2, 3));
    } elseif ($n === 12 && self::isDigits($s)) {
        $day = self::field(substr($s, 4, 3));
    } elseif ($n === 10 || $n === 12) {
        return ErrorKind::Structure;
    } else {
        return ErrorKind::Length;
    }
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    return ($day >= 1 && $day <= 366) || ($day >= 501 && $day <= 866) ? null : ErrorKind::Date;
}
// TESTS
public function testAcceptsBothForms(): void
{
    // The twelve-digit form issued since 2016.
    $this->expect('197419202757', null);
    // Day 399 falls between the male and female ranges.
    $this->expect('743992757V', ErrorKind::Date);
    // The old form must end in V or X.
    $this->expect('742192757Q', ErrorKind::Structure);
}

public function testCoversWorkedCases(): void
{
    $this->expect('742192757', ErrorKind::Length);
}
