// ==== aotearoa-national-health-index
// EXAMPLE: "ZZZ0016"
/// Seven upper-case characters. Letters omit I and O and count A=1 to Z=24. The original
/// format AAANNNC ends in a check digit: the first six values times 7 6 5 4 3 2, summed, modulo
/// 11; a remainder of 0 cannot make a check digit and is never issued; otherwise the check is
/// 11 minus the remainder, with 10 written as 0. The format issued from July 2026, AAANNAX,
/// ends in a check letter from a Modulus-23 sum; the mapping from that sum to the letter is not
/// confirmed against the HISO 10046 standard, so for that format only the shape is checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
    // A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
    const LETTERS: &[u8] = b"ABCDEFGHJKLMNPQRSTUVWXYZ";
    // Anything other than digits and upper-case letters is a Characters error.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Both formats are exactly seven characters long; anything else is a Length error.
    if s.len() != 7 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // True when the byte is one of the 24 NHI letters (so I and O are rejected).
    let letter = |c: u8| LETTERS.contains(&c);
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if !(b[..3].iter().all(|&c| letter(c)) && is_digits(&s[3..5])) {
        return Err(E::Structure);
    }
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if letter(b[5]) && letter(b[6]) {
        return Ok(());
    }
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if !is_digits(&s[5..7]) {
        return Err(E::Structure);
    }
    // Value of one character: a letter is its 1-based position in LETTERS, a digit its face
    // value. Only letters and digits can reach here, so the fallback 0 is never used.
    let value = |c: u8| match LETTERS.iter().position(|&l| l == c) {
        Some(i) => u32::try_from(i).unwrap_or(0) + 1,
        None => u32::from(c - b'0'),
    };
    // Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    let values: Vec<u32> = b[..6].iter().map(|&c| value(c)).collect();
    let remainder = weighted_sum(&values, &[7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if remainder == 0 {
        return Err(E::Checksum);
    }
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    if (11 - remainder) % 10 == u32::from(b[6] - b'0') { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_the_original_format() {
    // A valid original-format number whose check digit matches.
    assert_eq!(validate("ZZZ0024"), Ok(()));
    // Another valid number with ordinary letters, from the published test range.
    assert_eq!(validate("ABC1235"), Ok(()));
    // The same payload as a valid number with a wrong final digit fails the check.
    assert_eq!(validate("ZZZ0017"), Err(E::Checksum));
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    assert_eq!(validate("ZZI0016"), Err(E::Structure));
    // Lower-case letters are not accepted.
    assert_eq!(validate("zzz0016"), Err(E::Characters));
}
#[test]
fn accepts_the_new_format_shape() {
    // AAANNAX: the new format is accepted on shape alone.
    assert_eq!(validate("ABC12DV"), Ok(()));
    // A letter then a digit at the end fits neither format.
    assert_eq!(validate("ABC12D1"), Err(E::Structure));
    // The letter O is excluded from the alphabet in the new format too.
    assert_eq!(validate("ABC12OV"), Err(E::Structure));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("ZZZ001"), Err(E::Length));
}

// ==== brasil-cartao-nacional-de-saude
// EXAMPLE: "700 0000 0000 0005"
/// Fifteen digits, starting 1 or 2 (definitive) or 7, 8 or 9 (provisional), whose digits times
/// 15 down to 1 sum to a multiple of 11.
fn validate_compact(s: &str) -> Result<(), E> {
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    check_digits(s, &[15])?;
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    if !matches!(s.as_bytes()[0], b'1' | b'2' | b'7' | b'8' | b'9') {
        return Err(E::Structure);
    }
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    let weights: Vec<u32> = (1..=15).rev().collect();
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    if weighted_sum(&digits_of(s), &weights).is_multiple_of(11) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_the_weighted_sum() {
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    assert_eq!(validate("700000000000006"), Err(E::Checksum));
    // A leading 3 is not a card type that is issued.
    assert_eq!(validate("300000000000005"), Err(E::Structure));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("70000000000000"), Err(E::Length));
}

// ==== cesko-cestovni-pas
// EXAMPLE: "12345678"
/// Eight digits, or nine for some newer documents. No check digit is published, so only the
/// characters and the length are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    check_digits(s, &[8, 9])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1234567"), Err(E::Length));
}

// ==== kypros-national-passport-number
// EXAMPLE: "K12345678"
/// An older passport (before 13 December 2010) is E and six digits; a biometric passport is K
/// and eight digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    let ok = match s.as_bytes()[0] {
        b'E' => s.len() == 7,
        b'K' => s.len() == 9,
        _ => return Err(E::Structure),
    };
    // A known series letter with the other series' length (or any other length) is Length.
    if !ok {
        return Err(E::Length);
    }
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    if is_digits(&s[1..]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn accepts_both_generations() {
    // An older E-series passport number of seven characters.
    assert_eq!(validate("E123456"), Ok(()));
    // An E-series number with the K-series length is rejected on length.
    assert_eq!(validate("E12345678"), Err(E::Length));
    // X is not a passport series letter.
    assert_eq!(validate("X1234567"), Err(E::Structure));
}

// ==== ellada-dematerialised-securities-system
// EXAMPLE: "1234567890"
/// Ten digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: ten digits. No check digit is applied because none is published.
    check_digits(s, &[10])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456789"), Err(E::Length));
}

// ==== espana-tarjeta-sanitaria-individual
// EXAMPLE: "BBBB12345678"
/// Upper-case letters and digits. Each regional health service issues its own layout (the
/// national CIP-SNS code is sixteen characters; regional codes are shorter), and no common
/// check is published, so only the characters and a length of 8 to 16 are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (8..=16).contains(&s.len()) { Ok(()) } else { Err(E::Length) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("00000000000000000000"), Err(E::Length));
}

// ==== eire-individual-health-identifier
// EXAMPLE: "1234567890"
/// Ten digits. The Health Service Executive does not publish a check algorithm.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    check_digits(s, &[10])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456789"), Err(E::Length));
}

// ==== liechtenstein-national-identity-card-number
// EXAMPLE: "ID022143586"
/// Two upper-case letters followed by digits: eight by the published format, nine in the
/// published example (ID022143586), so both are accepted. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    letters_then_digits(s, 2, 8).or_else(|_| letters_then_digits(s, 2, 9))
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn letters_then_digits(s: &str, letters: usize, digits: usize) -> Result<(), E> {
    // Reject anything outside digits and upper-case letters first.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The total length is fixed by the layout.
    if s.len() != letters + digits {
        return Err(E::Length);
    }
    // The prefix must be all letters and the rest all digits.
    if is_upper(&s[..letters]) && is_digits(&s[letters..]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("ID0221435860"), Err(E::Length));
    assert_eq!(validate("0D022143586"), Err(E::Structure));
}

// ==== liechtenstein-passport-number
// EXAMPLE: "R00536"
/// One upper-case letter followed by five digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    letters_then_digits(s, 1, 5)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn letters_then_digits(s: &str, letters: usize, digits: usize) -> Result<(), E> {
    // Reject anything outside digits and upper-case letters first.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The total length is fixed by the layout.
    if s.len() != letters + digits {
        return Err(E::Length);
    }
    // The prefix must be all letters and the rest all digits.
    if is_upper(&s[..letters]) && is_digits(&s[letters..]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("R0053"), Err(E::Length));
    assert_eq!(validate("000536"), Err(E::Structure));
}

// ==== portugal-passaporte
// EXAMPLE: "C123456"
/// One upper-case letter followed by six digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    letters_then_digits(s, 1, 6)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn letters_then_digits(s: &str, letters: usize, digits: usize) -> Result<(), E> {
    // Reject anything outside digits and upper-case letters first.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The total length is fixed by the layout.
    if s.len() != letters + digits {
        return Err(E::Length);
    }
    // The prefix must be all letters and the rest all digits.
    if is_upper(&s[..letters]) && is_digits(&s[letters..]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("C12345"), Err(E::Length));
    assert_eq!(validate("0123456"), Err(E::Structure));
}

// ==== romania-pasaport
// EXAMPLE: "AB123456"
/// Two upper-case letters followed by six digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    letters_then_digits(s, 2, 6)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn letters_then_digits(s: &str, letters: usize, digits: usize) -> Result<(), E> {
    // Reject anything outside digits and upper-case letters first.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The total length is fixed by the layout.
    if s.len() != letters + digits {
        return Err(E::Length);
    }
    // The prefix must be all letters and the rest all digits.
    if is_upper(&s[..letters]) && is_digits(&s[letters..]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("AB12345"), Err(E::Length));
    assert_eq!(validate("0B123456"), Err(E::Structure));
}

// ==== slovensko-pas
// EXAMPLE: "AB1234567"
/// Two upper-case letters followed by seven digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    letters_then_digits(s, 2, 7)
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn letters_then_digits(s: &str, letters: usize, digits: usize) -> Result<(), E> {
    // Reject anything outside digits and upper-case letters first.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The total length is fixed by the layout.
    if s.len() != letters + digits {
        return Err(E::Length);
    }
    // The prefix must be all letters and the rest all digits.
    if is_upper(&s[..letters]) && is_digits(&s[letters..]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("AB123456"), Err(E::Length));
    assert_eq!(validate("0B1234567"), Err(E::Structure));
}

// ==== lietuva-pasas
// EXAMPLE: "12345678"
/// Eight digits, for a passport or an identity card. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: eight digits. No check digit is applied because none is published.
    check_digits(s, &[8])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1234567"), Err(E::Length));
}

// ==== malta-national-identification-number
// EXAMPLE: "0123456M"
/// Seven digits and a letter, one of A, B, G, H, L, M, P or Z, which records the place and era
/// of registration. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Seven digits plus one suffix letter make eight characters.
    if s.len() != 8 {
        return Err(E::Length);
    }
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    if is_digits(&s[..7]) && b"ABGHLMPZ".contains(&s.as_bytes()[7]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0123456"), Err(E::Length));
    assert_eq!(validate("A123456M"), Err(E::Structure));
}

// ==== malta-passport-number
// EXAMPLE: "1234567"
/// Seven digits, issued by the Civil Registration Directorate. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: seven digits. No check digit is applied because none is published.
    check_digits(s, &[7])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456"), Err(E::Length));
}

// ==== nederland-paspoort-nummer
// EXAMPLE: "SPECI2014"
/// Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is
/// never used (the digit 0 is). No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Dutch passports and identity cards share one document-number layout.
    dutch_document_number(s)
}
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters
/// (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
/// (else `Structure`). No check digit is published, so none is applied.
fn dutch_document_number(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The document number is always nine characters.
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    let shape = is_upper(&s[..2]) && b[8].is_ascii_digit() && !b.contains(&b'O');
    // Any deviation from that layout is a Structure error.
    if shape { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn rejects_the_letter_o() {
    // The letter O is never used in a document number.
    assert_eq!(validate("SPOCI2014"), Err(E::Structure));
    // The second character must be a letter, not a digit.
    assert_eq!(validate("S1ECI2014"), Err(E::Structure));
    // The last character must be a digit.
    assert_eq!(validate("SPECI201X"), Err(E::Structure));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("SPECI201"), Err(E::Length));
}

// ==== nederland-identiteitskaart-nummer
// EXAMPLE: "IZR123456"
/// Nine upper-case characters in the passport-number layout: two letters, six letters or
/// digits, and a digit. The letter O is never used (the digit 0 is). No check digit is
/// published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Identity cards use the same document-number layout as Dutch passports.
    dutch_document_number(s)
}
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters
/// (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
/// (else `Structure`). No check digit is published, so none is applied.
fn dutch_document_number(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The document number is always nine characters.
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    let shape = is_upper(&s[..2]) && b[8].is_ascii_digit() && !b.contains(&b'O');
    // Any deviation from that layout is a Structure error.
    if shape { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("IZR12345"), Err(E::Length));
    assert_eq!(validate("0ZR123456"), Err(E::Structure));
}

// ==== pilipinas-philhealth-identification-number
// EXAMPLE: "12-345678901-2"
/// Twelve digits. PhilHealth publishes no check-digit algorithm; a number is confirmed only
/// against its membership records.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    check_digits(s, &[12])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("12345678901"), Err(E::Length));
}

// ==== hanguk-jumin-deungnok-beonho
// EXAMPLE: "800101-1234567"
/// Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the
/// 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no
/// valid check digit, so the old check is not applied: only the date.
fn validate_compact(s: &str) -> Result<(), E> {
    // Digits only (else Characters), thirteen of them (else Length).
    check_digits(s, &[13])?;
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    let century = match s.as_bytes()[6] {
        b'9' | b'0' => 1800,
        b'1' | b'2' | b'5' | b'6' => 1900,
        _ => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if is_calendar_date(century + field(&s[0..2]), field(&s[2..4]), field(&s[4..6])) {
        Ok(())
    } else {
        Err(E::Date)
    }
}
// TESTS
#[test]
fn uses_the_century_digit() {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    assert_eq!(validate("000229-3000000"), Ok(()));
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    assert_eq!(validate("000229-1000000"), Err(E::Date));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("800101123456"), Err(E::Length));
}

// ==== misr-al-raqm-al-qawmi
// EXAMPLE: "29001011234567"
/// Fourteen digits: a century digit (2 for the 1900s, 3 for the 2000s), YYMMDD, a two-digit
/// governorate code, a four-digit serial and a final digit. The check-digit algorithm is not
/// published, so the century, the date and the governorate are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    // Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    // governorates, and 88 for people born abroad.
    const GOVERNORATES: [u32; 28] = [
        1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
        33, 34, 35, 88,
    ];
    // Digits only (else Characters), fourteen of them (else Length).
    check_digits(s, &[14])?;
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    let century = match s.as_bytes()[0] {
        b'2' => 1900,
        b'3' => 2000,
        _ => return Err(E::Structure),
    };
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if !is_calendar_date(century + field(&s[1..3]), field(&s[3..5]), field(&s[5..7])) {
        return Err(E::Date);
    }
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    if GOVERNORATES.contains(&field(&s[7..9])) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn checks_century_date_and_governorate() {
    // Century digit 1 is not issued.
    assert_eq!(validate("19001011234567"), Err(E::Structure));
    // 30 February 1990 is not a real date.
    assert_eq!(validate("29002301234567"), Err(E::Date));
    // Governorate 99 does not exist.
    assert_eq!(validate("29001019934567"), Err(E::Structure));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("2900101123456"), Err(E::Length));
}

// ==== viet-nam-can-cuoc-cong-dan
// EXAMPLE: "001 0 80 123456"
/// Twelve digits: a three-digit province or country code, a sex-and-century digit, the last
/// two digits of the year of birth, and six random digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: twelve digits. No check digit is applied because none is published.
    check_digits(s, &[12])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("00108012345"), Err(E::Length));
}

// ==== pakistan-computerized-national-identity-card
// EXAMPLE: "35202-1234567-1"
/// Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a
/// seven-digit family number, and a final digit that is odd for a male and even for a female.
/// There is no check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Digits only (else Characters), thirteen of them (else Length).
    check_digits(s, &[13])?;
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (b'1'..=b'7').contains(&s.as_bytes()[0]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("352021234567"), Err(E::Length));
    assert_eq!(validate("0520212345671"), Err(E::Structure));
}

// ==== colombia-cedula-de-ciudadania
// EXAMPLE: "1.020.304.050"
/// Six to ten digits, usually written with dots as thousands separators. There is no check
/// digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    check_digits(s, &[6, 7, 8, 9, 10])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("10203040500"), Err(E::Length));
}

// ==== nigeria-national-identification-number
// EXAMPLE: "12345678901"
/// Eleven digits. No check-digit algorithm is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: eleven digits. No check digit is applied because none is published.
    check_digits(s, &[11])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1234567890"), Err(E::Length));
}

// ==== peru-documento-nacional-de-identidad
// EXAMPLE: "10117410-2"
/// Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r
/// the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`;
/// either is accepted.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Eight digits alone, or eight digits plus the check character.
    if s.len() != 8 && s.len() != 9 {
        return Err(E::Length);
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if !is_digits(&s[..8]) {
        return Err(E::Characters);
    }
    // Without the optional check character there is nothing more to verify.
    if s.len() == 8 {
        return Ok(());
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    let r = usize::try_from(weighted_sum(&digits_of(&s[..8]), &[3, 2, 7, 6, 5, 4, 3, 2]) % 11).unwrap_or(0);
    let check = s.as_bytes()[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if b"65432110987"[r] == check || b"KJIHGFEDCBA"[r] == check { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn accepts_with_or_without_the_check_character() {
    // The bare eight-digit number has no check to fail.
    assert_eq!(validate("10117410"), Ok(()));
    // The letter form of the check character is accepted (G pairs with digit 2).
    assert_eq!(validate("10117410-G"), Ok(()));
    // A wrong check digit is rejected.
    assert_eq!(validate("10117410-3"), Err(E::Checksum));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1011741020"), Err(E::Length));
}

// ==== republica-dominicana-cedula-de-identidad-y-electoral
// EXAMPLE: "001-1391820-5"
/// Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The
/// check is a Luhn check over all eleven digits, but a few early numbers fail it and are still
/// valid, so `validate` checks only the characters and the length; call [`luhn_check_passes`]
/// to apply the check as a warning.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    check_digits(s, &[11])
}
/// True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
/// not a rejection: a few early numbers fail it and are still valid.
///
/// ```
/// assert!(republica_dominicana_cedula_de_identidad_y_electoral::luhn_check_passes("001-1391820-5"));
/// ```
#[must_use]
pub fn luhn_check_passes(value: &str) -> bool {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    luhn_valid(&compact(value))
}
// TESTS
#[test]
fn luhn_is_advisory() {
    // A number failing Luhn is still accepted by validate.
    assert_eq!(validate("001-1391820-4"), Ok(()));
    // The advisory check reports the Luhn failure.
    assert!(!luhn_check_passes("001-1391820-4"));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0011391820"), Err(E::Length));
}

// ==== costa-rica-cedula-de-identidad
// COMPACT: keeps nothing but digits; the written form P-TTTT-AAAA is checked part by part
// EXAMPLE: "1-0613-0584"
/// A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
/// Written with dashes, each part is checked; written as one number, nine digits (or ten with a
/// leading zero) are required. There is no check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    check_digits(s, &[9, 10])?;
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    let s = if s.len() == 10 {
        s.strip_prefix('0').ok_or(E::Structure)?
    } else {
        s
    };
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if s.starts_with('0') { Err(E::Structure) } else { Ok(()) }
}
fn compact(value: &str) -> String {
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    let parts: Vec<&str> = value.trim().split('-').collect();
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if parts.len() == 3 && parts.iter().all(|p| is_digits(p)) && parts[0].len() == 1 && parts[1].len() <= 4 && parts[2].len() <= 4 {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        format!("{}{:0>4}{:0>4}", parts[0], parts[1], parts[2])
    } else {
        // Any other written form: just remove separators and let validate_compact judge it.
        strip_separators(value)
    }
}
// TESTS
#[test]
fn reads_the_dashed_form() {
    // The dashed form with short parts is zero-padded to nine digits.
    assert_eq!(compact("1-613-584"), "106130584");
    // That padded form is then accepted.
    assert_eq!(validate("1-613-584"), Ok(()));
    // The ten-digit form with a leading zero is accepted.
    assert_eq!(validate("0106130584"), Ok(()));
    // After the leading zero is dropped, province 0 remains, which does not exist.
    assert_eq!(validate("0006130584"), Err(E::Structure));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("10613058"), Err(E::Length));
}

// ==== guatemala-codigo-unico-de-identificacion
// EXAMPLE: "2643 13860 0101"
/// Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to
/// 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula,
/// so the department and the municipality are checked, not the check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    const MUNICIPALITIES: [u32; 22] = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    check_digits(s, &[13])?;
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    let department = field(&s[9..11]);
    let municipality = field(&s[11..13]);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    let Some(&count) = usize::try_from(department).ok().and_then(|d| d.checked_sub(1)).and_then(|i| MUNICIPALITIES.get(i)) else {
        return Err(E::Structure);
    };
    // The municipality must be 01 up to that department's count, else Structure.
    if (1..=count).contains(&municipality) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn checks_department_and_municipality() {
    // Department 23 does not exist.
    assert_eq!(validate("2643138602301"), Err(E::Structure));
    // Department 01 has only 17 municipalities, so 18 is out of range.
    assert_eq!(validate("2643138600118"), Err(E::Structure));
    // Municipality 17, the last one in department 01, is accepted.
    assert_eq!(validate("2643138600117"), Ok(()));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("264313860010"), Err(E::Length));
}

// ==== mauritius-national-identity-card-number
// EXAMPLE: "J0101801234565"
/// Fourteen characters: the first letter of the surname at birth, the date of birth DDMMYY, a
/// six-digit serial and a check character. Over the alphabet 0-9A-Z, the first thirteen
/// characters' positions times 14 down to 2 are summed, and the check is the character at
/// (17 minus the sum) modulo 17.
fn validate_compact(s: &str) -> Result<(), E> {
    // The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
    // Only the first 17 entries (0-9, A-G) can appear as a check character.
    const ALPHABET: &[u8] = b"0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if s.len() != 14 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    if !b[0].is_ascii_uppercase() || !is_digits(&s[1..13]) {
        return Err(E::Structure);
    }
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if !is_month_day(field(&s[3..5]), field(&s[1..3])) {
        return Err(E::Date);
    }
    // Value of a character: its index in ALPHABET (always found, since s is upper alnum).
    let value = |c: u8| u32::try_from(ALPHABET.iter().position(|&a| a == c).unwrap_or(0)).unwrap_or(0);
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    let sum: u32 = b[..13].iter().zip((2..=14).rev()).map(|(&c, w)| value(c) * w).sum();
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    let index = usize::try_from((17 - sum % 17) % 17).unwrap_or(0);
    // The last character (position 13) must be ALPHABET[index], else a Checksum error.
    if ALPHABET[index] == b[13] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_date_and_check_character() {
    // A wrong check character is rejected.
    assert_eq!(validate("J0101801234566"), Err(E::Checksum));
    // Day 32 is not a real day of the month.
    assert_eq!(validate("J3201801234565"), Err(E::Date));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("J010180123456"), Err(E::Length));
    assert_eq!(validate("00101801234565"), Err(E::Structure));
}

// ==== ghana-card-personal-identification-number
// EXAMPLE: "GHA-123456789-1"
/// Three upper-case letters (GHA for a citizen), a run of eight to ten digits, and a final check
/// character, usually written with hyphens (GHA-123456789-1). The check-character algorithm is
/// not published, so the prefix and the shape are checked, not the checksum.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if !(12..=14).contains(&s.len()) {
        return Err(E::Length);
    }
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    if is_upper(&s[..3]) && is_digits(&s[3..s.len() - 1]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("00000000000000000000"), Err(E::Length));
    assert_eq!(validate("0HA1234567891"), Err(E::Structure));
}

// ==== ityopya-fayda-identification-number
// EXAMPLE: "1234 5678 9012"
/// Twelve digits, the Fayda Identification Number (FIN). The number encodes nothing personal
/// and no check-digit algorithm is published. Not the six-digit Fayda alternative number.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: twelve digits. No check digit is applied because none is published.
    check_digits(s, &[12])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("12345678901"), Err(E::Length));
}

// ==== bangladesh-national-identity-card
// EXAMPLE: "1234567890"
/// Ten digits (the smart card, since 2016), thirteen (the older laminated card), or seventeen
/// (the thirteen-digit number with the four-digit year of birth in front). The check-digit
/// algorithm is not published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    check_digits(s, &[10, 13, 17])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456789"), Err(E::Length));
}

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
// EXAMPLE: "31234567890123"
/// Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of
/// birth, the issuing district, a sequence and a check digit. The check-digit formula is not
/// published, so the length, the digits and the first digit's range are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Digits only (else Characters), fourteen of them (else Length).
    check_digits(s, &[14])?;
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (b'1'..=b'6').contains(&s.as_bytes()[0]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("3123456789012"), Err(E::Length));
    assert_eq!(validate("01234567890123"), Err(E::Structure));
}

// ==== sri-lanka-national-identity-card
// EXAMPLE: "742192757V"
/// Two forms. Before 2016: nine digits and V or X: the two-digit year of birth, the day of the
/// year (plus 500 for a woman), a serial and a check digit. Since 2016: twelve digits: the
/// four-digit year, the same day of the year, a four-digit serial and the check digit. The
/// check-digit algorithm is not published, so only the shape and the day of the year (1 to 366,
/// or 501 to 866) are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    let day = match s.len() {
        10 if is_digits(&s[..9]) && matches!(s.as_bytes()[9], b'V' | b'X') => field(&s[2..5]),
        12 if is_digits(s) => field(&s[4..7]),
        10 | 12 => return Err(E::Structure),
        _ => return Err(E::Length),
    };
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    if (1..=366).contains(&day) || (501..=866).contains(&day) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn accepts_both_forms() {
    // The twelve-digit form issued since 2016.
    assert_eq!(validate("197419202757"), Ok(()));
    // Day 399 falls between the male and female ranges.
    assert_eq!(validate("743992757V"), Err(E::Date));
    // The old form must end in V or X.
    assert_eq!(validate("742192757Q"), Err(E::Structure));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("742192757"), Err(E::Length));
}
