// ==== canada-social-insurance-number
// EXAMPLE: "046 454 286"
/// Nine digits passing the Luhn check.
fn validate_compact(s: &str) -> Result<(), E> {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    check_digits(s, &[9])?;
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    if luhn_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_luhn_digit() {
    assert_eq!(validate("046 454 286"), Ok(()));
    assert_eq!(validate("046 454 287"), Err(E::Checksum));
}

// ==== australia-tax-file-number
// EXAMPLE: "123 456 782"
/// Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.
fn validate_compact(s: &str) -> Result<(), E> {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    check_digits(s, &[9])?;
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if weighted_sum(&digits_of(s), &[1, 4, 3, 7, 5, 8, 6, 9, 10]).is_multiple_of(11) {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn checks_nine_digit_weights() {
    assert_eq!(validate("123 456 782"), Ok(()));
    assert_eq!(validate("123 456 78"), Err(E::Length));
    assert_eq!(validate("123 456 783"), Err(E::Checksum));
}

// ==== bharat-aadhaar
// EXAMPLE: "2341 2341 2346"
/// Twelve digits, the first 2 to 9, the last a Verhoeff check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // An Aadhaar number is always twelve digits.
    check_digits(s, &[12])?;
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if s.starts_with('0') || s.starts_with('1') {
        return Err(E::Structure);
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    if verhoeff_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn rejects_a_leading_one_and_a_wrong_check() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    assert_eq!(validate("1341 2341 2346"), Err(E::Structure));
    // The example number with its last digit changed fails the Verhoeff check.
    assert_eq!(validate("2341 2341 2345"), Err(E::Checksum));
}

// ==== chile-rol-unico-nacional
// EXAMPLE: "12.345.678-5"
/// One to eight digits and a check digit or K: weights 2 to 7 repeating from the right, 11 minus
/// the sum modulo 11 (11 is 0, 10 is K). Upper case K only.
fn validate_compact(s: &str) -> Result<(), E> {
    let b = s.as_bytes();
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    let shape = !b.is_empty()
        && b[..b.len() - 1].iter().all(u8::is_ascii_digit)
        && (b[b.len() - 1].is_ascii_digit() || b[b.len() - 1] == b'K');
    // Any other character (a lower-case k included) is reported as Characters.
    if !shape {
        return Err(E::Characters);
    }
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if !(2..=9).contains(&b.len()) {
        return Err(E::Length);
    }
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    let sum: u32 = digits_of(&s[..s.len() - 1])
        .iter()
        .rev()
        .enumerate()
        .map(|(i, n)| n * (2 + u32::try_from(i % 6).unwrap_or(0)))
        .sum();
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    let expected = match 11 - sum % 11 {
        11 => b'0',
        10 => b'K',
        n => b'0' + u8::try_from(n).unwrap_or(0),
    };
    // The computed character must equal the last character as given, else Checksum.
    if expected == b[b.len() - 1] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_short_body_and_k_or_zero_check() {
    assert_eq!(validate("1-9"), Ok(()));
    assert_eq!(validate("100008-K"), Ok(()));
    assert_eq!(validate("100002-0"), Ok(()));
    assert_eq!(validate("100008-k"), Err(E::Characters));
    assert_eq!(validate("12.345.678-0"), Err(E::Checksum));
}

// ==== uruguay-cedula-de-identidad
// EXAMPLE: "1.234.567-2"
/// Six or seven digits and a check digit: the digits, left-padded to seven, times
/// 2 9 8 7 6 3 4, and 10 minus the sum modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    check_digits(s, &[7, 8])?;
    // The body is everything but the last (check) digit.
    let mut body = digits_of(&s[..s.len() - 1]);
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    while body.len() < 7 {
        body.insert(0, 0);
    }
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    let check = (10 - weighted_sum(&body, &[2, 9, 8, 7, 6, 3, 4]) % 10) % 10;
    // Compare with the last digit as given; a mismatch is Checksum.
    if u64::from(check) == number(&s[s.len() - 1..]) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_six_and_seven_digit_bodies() {
    assert_eq!(validate("1.234.567-2"), Ok(()));
    assert_eq!(validate("123.456-1"), Ok(()));
    assert_eq!(validate("123.456-2"), Err(E::Checksum));
}

// ==== ecuador-cedula-de-identidad
// EXAMPLE: "1710034065"
/// Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights
/// 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // A cédula is exactly ten digits.
    check_digits(s, &[10])?;
    let d = digits_of(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    let province = field(&s[0..2]);
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if !((1..=24).contains(&province) || province == 30) || d[2] > 5 {
        return Err(E::Structure);
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    let sum: u32 = d[..9]
        .iter()
        .enumerate()
        .map(|(i, n)| {
            // Even positions (first, third, ...) are doubled; odd positions are kept.
            let product = n * if i % 2 == 0 { 2 } else { 1 };
            // Reduce a product of 10 to 18 to its digit sum.
            if product > 9 { product - 9 } else { product }
        })
        .sum();
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    if (10 - sum % 10) % 10 == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_province_abroad_and_person_digit() {
    assert_eq!(validate("1710034065"), Ok(()));
    assert_eq!(validate("3010034068"), Ok(()));
    assert_eq!(validate("2510034065"), Err(E::Structure));
    assert_eq!(validate("1760034065"), Err(E::Structure));
    assert_eq!(validate("1710034066"), Err(E::Checksum));
}

// ==== argentina-codigo-unico-de-identificacion-laboral
// EXAMPLE: "20-12345678-6"
/// Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check
/// from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
fn validate_compact(s: &str) -> Result<(), E> {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    check_digits(s, &[11])?;
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if !["20", "23", "24", "27", "30", "33", "34"].contains(&&s[..2]) {
        return Err(E::Structure);
    }
    let d = digits_of(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    let check = match 11 - weighted_sum(&d, &[5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11 {
        11 => 0,
        n => n,
    };
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    if check != 10 && check == d[10] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("2012345678"), Err(E::Length));
    assert_eq!(validate("00123456786"), Err(E::Structure));
    assert_eq!(validate("30123456786"), Err(E::Checksum));
}

// ==== mexico-clave-unica-de-registro-de-poblacion
// COMPACT: none; the value is taken exactly as given
// EXAMPLE: "GODE561231HDFRRN00"
/// Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
/// consonant block, a disambiguating character, and a check digit from the position-weighted
/// (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if s.is_empty() || !s.chars().all(|c| c.is_ascii_digit() || c.is_ascii_uppercase() || c == 'Ñ') {
        return Err(E::Characters);
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if s.chars().count() != 18 {
        return Err(E::Length);
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if !s.is_ascii() {
        return Err(E::Structure);
    }
    let b = s.as_bytes();
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    let shape = is_upper(&s[0..4])
        && is_digits(&s[4..10])
        && matches!(b[10], b'H' | b'M' | b'X')
        && is_upper(&s[11..16])
        && is_upper_alnum(&s[16..17])
        && b[17].is_ascii_digit();
    // A character of the right kind in the wrong place is Structure.
    if !shape {
        return Err(E::Structure);
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if !is_month_day(field(&s[6..8]), field(&s[8..10])) {
        return Err(E::Date);
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    let value = |c: u8| -> u32 {
        match c {
            b'0'..=b'9' => u32::from(c - b'0'),
            b'A'..=b'N' => u32::from(c - b'A') + 10,
            _ => u32::from(c - b'A') + 11,
        }
    };
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    let sum: u32 = b[..17]
        .iter()
        .zip((2..=18).rev())
        .map(|(&c, w)| value(c) * w)
        .sum();
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    if (10 - sum % 10) % 10 == u32::from(b[17] - b'0') { Ok(()) } else { Err(E::Checksum) }
}
fn compact(value: &str) -> String {
    // A CURP has no separators to strip, so the value is used exactly as given.
    value.to_string()
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("GODE561231HDFRRN0"), Err(E::Length));
    assert_eq!(validate("0ODE561231HDFRRN00"), Err(E::Structure));
    assert_eq!(validate("GODE560231HDFRRN00"), Err(E::Date));
    assert_eq!(validate("AODE561231HDFRRN00"), Err(E::Checksum));
}

#[test]
fn checks_sex_letter_and_enye() {
    assert_eq!(validate("GODE560229XDFRRN04"), Ok(()));
    assert_eq!(validate("GODE561231ÑDFRRN00"), Err(E::Structure));
    assert_eq!(validate("GODE561231ZDFRRN00"), Err(E::Structure));
}

// ==== south-africa-identity-number
// EXAMPLE: "8001015009087"
/// Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further
/// digit, and a Luhn check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // A South African ID number is thirteen digits.
    check_digits(s, &[13])?;
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if !is_month_day(field(&s[2..4]), field(&s[4..6])) {
        return Err(E::Date);
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if !matches!(s.as_bytes()[10], b'0' | b'1') {
        return Err(E::Structure);
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    if luhn_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("8001015009287"), Err(E::Structure));
}

// ==== singapore-national-registration-identity-card
// EXAMPLE: "S1234567D"
/// A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
/// digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked
/// up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if !matches!(b[0], b'S' | b'T' | b'F' | b'G') || !is_digits(&s[1..8]) || !b[8].is_ascii_uppercase() {
        return Err(E::Structure);
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    let offset = if matches!(b[0], b'T' | b'G') { 4 } else { 0 };
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    let sum = weighted_sum(&digits_of(&s[1..8]), &[2, 7, 6, 5, 4, 3, 2]) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    let table: &[u8] = if matches!(b[0], b'S' | b'T') { b"JZIHGFEDCBA" } else { b"XWUTRQPNMLK" };
    // The looked-up letter must equal the ninth character, else Checksum.
    if table[usize::try_from(sum % 11).unwrap_or(0)] == b[8] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("S1234567"), Err(E::Length));
    assert_eq!(validate("01234567D"), Err(E::Structure));
    assert_eq!(validate("F1234567D"), Err(E::Checksum));
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
// EXAMPLE: "A123456789"
/// A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
/// letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
/// eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only upper-case letters and digits occur; anything else is Characters.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // One letter and nine digits: ten characters.
    if s.len() != 10 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if !b[0].is_ascii_uppercase() || !matches!(b[1], b'1' | b'2' | b'8' | b'9') || !is_digits(&s[1..]) {
        return Err(E::Structure);
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    let letters = b"ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    let code = u32::try_from(letters.iter().position(|&c| c == b[0]).unwrap_or(0)).unwrap_or(0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    let d = digits_of(&s[1..]);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    let sum = code / 10 + code % 10 * 9 + weighted_sum(&d, &[8, 7, 6, 5, 4, 3, 2, 1]) + d[8];
    // The total must be a multiple of 10, else Checksum.
    if sum.is_multiple_of(10) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0123456789"), Err(E::Structure));
    assert_eq!(validate("B123456789"), Err(E::Checksum));
}

// ==== nihon-kojin-bango
// EXAMPLE: "1234 5678 9018"
/// Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the
/// right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.
fn validate_compact(s: &str) -> Result<(), E> {
    // An Individual Number (My Number) is twelve digits.
    check_digits(s, &[12])?;
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    let sum: u32 = digits_of(&s[..11])
        .iter()
        .rev()
        .zip([2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])
        .map(|(n, w)| n * w)
        .sum();
    let remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    let check = if remainder <= 1 { 0 } else { 11 - remainder };
    // The twelfth digit must equal the computed check, else Checksum.
    if u64::from(check) == number(&s[11..]) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_remainders_zero_and_one() {
    assert_eq!(validate("1234 5678 9018"), Ok(()));
    assert_eq!(validate("100000000080"), Ok(()));
    assert_eq!(validate("100000000030"), Ok(()));
    assert_eq!(validate("1234 5678 9019"), Err(E::Checksum));
}

// ==== zhongguo-jumin-shenfenzheng-haoma
// COMPACT: none; the value is taken exactly as given
// EXAMPLE: "11010519491231002X"
/// Eighteen characters: a six-digit region, a birth date YYYYMMDD, a three-digit sequence and a
/// check (a digit or X) from weights 7 9 10 5 8 4 2 1 6 3 7 9 10 5 8 4 2 modulo 11, looked up in
/// 10X98765432 (ISO 7064 MOD 11-2).
fn validate_compact(s: &str) -> Result<(), E> {
    let b = s.as_bytes();
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    let shape = !b.is_empty()
        && b[..b.len() - 1].iter().all(u8::is_ascii_digit)
        && (b[b.len() - 1].is_ascii_digit() || b[b.len() - 1] == b'X');
    if !shape {
        return Err(E::Characters);
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if b.len() != 18 {
        return Err(E::Length);
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if !is_calendar_date(field(&s[6..10]), field(&s[10..12]), field(&s[12..14])) {
        return Err(E::Date);
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    let index = weighted_sum(&digits_of(&s[..17]), &weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    if b"10X98765432"[usize::try_from(index).unwrap_or(0)] == b[17] { Ok(()) } else { Err(E::Checksum) }
}
fn compact(value: &str) -> String {
    // The number has no separators to strip, so the value is used exactly as given.
    value.to_string()
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("01010519491231002X"), Err(E::Checksum));
}

#[test]
fn checks_check_x_and_leap_years() {
    assert_eq!(validate("11010519491231002X"), Ok(()));
    assert_eq!(validate("110105200002290021"), Ok(()));
    assert_eq!(validate("11010519000229002X"), Err(E::Date));
    assert_eq!(validate("11010519491231002x"), Err(E::Characters));
    assert_eq!(validate("110105491231002"), Err(E::Length));
}

// ==== yisrael-teudat-zehut
// EXAMPLE: "000000018"
/// Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's
/// digits added, the total divisible by 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // The full nine-digit form, including leading zeros, is required.
    check_digits(s, &[9])?;
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    let total: u32 = digits_of(s)
        .iter()
        .enumerate()
        .map(|(i, n)| {
            // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
            let product = n * if i % 2 == 0 { 1 } else { 2 };
            // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
            if product > 9 { product - 9 } else { product }
        })
        .sum();
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    if total.is_multiple_of(10) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_nine_digits_and_luhn() {
    assert_eq!(validate("000000018"), Ok(()));
    assert_eq!(validate("18"), Err(E::Length));
    assert_eq!(validate("000000019"), Err(E::Checksum));
}

// ==== iran-kod-e-melli
// EXAMPLE: "0499370899"
/// Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down
/// to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).
fn validate_compact(s: &str) -> Result<(), E> {
    // A national code is ten digits (the first three identify the issuing office).
    check_digits(s, &[10])?;
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if s.bytes().all(|b| b == s.as_bytes()[0]) {
        return Err(E::Structure);
    }
    let d = digits_of(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    let remainder = weighted_sum(&d, &[10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    let check = if remainder < 2 { remainder } else { 11 - remainder };
    // The tenth digit must equal the computed check, else Checksum.
    if check == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_repeated_digits_and_low_remainders() {
    assert_eq!(validate("0499370899"), Ok(()));
    assert_eq!(validate("0499370090"), Ok(()));
    assert_eq!(validate("0499370041"), Ok(()));
    assert_eq!(validate("1111111111"), Err(E::Structure));
    assert_eq!(validate("0499370890"), Err(E::Checksum));
}

// ==== al-imarat-raqm-al-huwiyah
// EXAMPLE: "784-1980-1234567-8"
/// Fifteen digits beginning 784 (the country code) and a Luhn check. The issuer does not
/// publish the check; vendors document it, so a checksum failure deserves a second look.
fn validate_compact(s: &str) -> Result<(), E> {
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    check_digits(s, &[15])?;
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if !s.starts_with("784") {
        return Err(E::Structure);
    }
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    if luhn_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("084198012345678"), Err(E::Structure));
    assert_eq!(validate("784098012345678"), Err(E::Checksum));
}

// ==== hong-kong-identity-card
// COMPACT: also removes the brackets around the check digit
// EXAMPLE: "A123456(3)"
/// One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a
/// single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus
/// the sum modulo 11 (10 is A, 11 is 0).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The number of leading letters: one for most cards, two for some later series.
    let letters = s.bytes().take_while(u8::is_ascii_uppercase).count();
    let b = s.as_bytes();
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    let shape = (1..=2).contains(&letters)
        && b.len() == letters + 7
        && is_digits(&s[letters..letters + 6])
        && (b[b.len() - 1].is_ascii_digit() || b[b.len() - 1] == b'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if !shape {
        return Err(if (8..=9).contains(&b.len()) { E::Structure } else { E::Length });
    }
    // Letter values: A is 10 through Z at 35.
    let letter = |c: u8| u32::from(c - b'A') + 10;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. b[letters - 1] is the last
    // letter.
    let mut values = vec![if letters == 1 { 36 } else { letter(b[0]) }, letter(b[letters - 1])];
    // Then the six digits, giving eight values in all.
    values.extend(digits_of(&s[letters..letters + 6]));
    // The eight values are weighted 9 down to 2 from the left.
    let sum = weighted_sum(&values, &[9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    let expected = match 11 - sum % 11 {
        11 => b'0',
        10 => b'A',
        n => b'0' + u8::try_from(n).unwrap_or(0),
    };
    // The computed character must equal the last character, else Checksum.
    if expected == b[b.len() - 1] { Ok(()) } else { Err(E::Checksum) }
}
fn compact(value: &str) -> String {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    strip_separators(value).replace(['(', ')'], "")
}
// TESTS
#[test]
fn checks_one_and_two_letter_prefixes() {
    assert_eq!(validate("A123456(3)"), Ok(()));
    assert_eq!(validate("AB123402(A)"), Ok(()));
    assert_eq!(validate("A123404(0)"), Ok(()));
    assert_eq!(validate("ABC12345(6)"), Err(E::Structure));
    assert_eq!(validate("A123456(B)"), Err(E::Structure));
    assert_eq!(validate("A123456(4)"), Err(E::Checksum));
}

// ==== prathet-thai-lek-prajam-tua-prachachon
// EXAMPLE: "1-1017-00203-51-4"
/// Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11)
/// modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    check_digits(s, &[13])?;
    let d = digits_of(s);
    // The first twelve digits are weighted 13 down to 2 from the left.
    let sum = weighted_sum(&d, &[13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    if (11 - sum % 11) % 10 == d[12] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0101700203514"), Err(E::Checksum));
}

// ==== australia-individual-healthcare-identifier
// EXAMPLE: "8003 6087 6543 2109"
/// Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.
fn validate_compact(s: &str) -> Result<(), E> {
    // An IHI is sixteen digits, in the same format as a card number.
    check_digits(s, &[16])?;
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if !s.starts_with("800360") {
        return Err(E::Structure);
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    if luhn_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("800360876543210"), Err(E::Length));
    assert_eq!(validate("0003608765432109"), Err(E::Structure));
    assert_eq!(validate("8003600765432109"), Err(E::Checksum));
}

// ==== united-states-social-security-number
// EXAMPLE: "123-45-6789"
/// Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an
/// area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.
fn validate_compact(s: &str) -> Result<(), E> {
    // An SSN is nine digits.
    check_digits(s, &[9])?;
    // Digits 1-3 are the area number.
    let area = field(&s[..3]);
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if area == 0 || area == 666 || area >= 900 || &s[3..5] == "00" || &s[5..] == "0000" {
        return Err(E::Structure);
    }
    Ok(())
}
// TESTS
#[test]
fn checks_excluded_area_group_and_serial() {
    assert_eq!(validate("123-45-6789"), Ok(()));
    assert_eq!(validate("000-45-6789"), Err(E::Structure));
    assert_eq!(validate("666-45-6789"), Err(E::Structure));
    assert_eq!(validate("900-45-6789"), Err(E::Structure));
    assert_eq!(validate("123-00-6789"), Err(E::Structure));
    assert_eq!(validate("123-45-0000"), Err(E::Structure));
}

// ==== qazaqstan-zheke-saikestendiru-nomiri
// EXAMPLE: "950101300016"
/// Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s,
/// 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11
/// modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never
/// issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // An IIN is twelve digits.
    check_digits(s, &[12])?;
    let d = digits_of(s);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if !(1..=6).contains(&d[6]) {
        return Err(E::Structure);
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    let century = 1800 + (d[6] - 1) / 2 * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if !is_calendar_date(century + field(&s[0..2]), field(&s[2..4]), field(&s[4..6])) {
        return Err(E::Date);
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    let mut check = weighted_sum(&d, &[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if check == 10 {
        check = weighted_sum(&d, &[3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    if check != 10 && check == d[11] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("050101300016"), Err(E::Checksum));
}

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
// EXAMPLE: "3006321856"
/// Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    check_digits(s, &[10])?;
    // Signed integers, because the first weight is negative.
    let d: Vec<i64> = digits_of(s).into_iter().map(i64::from).collect();
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (zip stops after nine weights).
    let sum: i64 = d.iter().zip([-1, 5, 7, 9, 4, 6, 10, 5, 7]).map(|(a, w)| a * w).sum();
    // rem_euclid keeps the remainder in 0 to 10 even for a negative sum; then modulo 10 turns
    // 10 into 0. The result must equal the tenth digit, else Checksum.
    if sum.rem_euclid(11) % 10 == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("300632185"), Err(E::Length));
    assert_eq!(validate("0006321856"), Err(E::Checksum));
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
// EXAMPLE: "1000000008"
/// Ten digits beginning 1 (a citizen) or 2 (a resident, the iqama number), and a Luhn check.
fn validate_compact(s: &str) -> Result<(), E> {
    // Both the national ID and the iqama are ten digits.
    check_digits(s, &[10])?;
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if !s.starts_with('1') && !s.starts_with('2') {
        return Err(E::Structure);
    }
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    if luhn_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0000000008"), Err(E::Structure));
    assert_eq!(validate("2000000008"), Err(E::Checksum));
}

// ==== malaysia-kad-pengenalan
// EXAMPLE: "800101-14-5678"
/// Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the
/// date (its century is not encoded) is the only rule.
fn validate_compact(s: &str) -> Result<(), E> {
    // A MyKad number is twelve digits.
    check_digits(s, &[12])?;
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    if is_month_day(field(&s[2..4]), field(&s[4..6])) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn checks_month_day_and_leap_day() {
    assert_eq!(validate("800101-14-5678"), Ok(()));
    assert_eq!(validate("990229-14-5678"), Ok(()));
    assert_eq!(validate("800230-14-5678"), Err(E::Date));
}

// ==== indonesia-nomor-induk-kependudukan
// EXAMPLE: "3171 0145 0180 0001"
/// Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for
/// a woman, and a four-digit sequence. No published check digit, so the date is the only other
/// rule.
fn validate_compact(s: &str) -> Result<(), E> {
    // A NIK is sixteen digits.
    check_digits(s, &[16])?;
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if s.starts_with("00") {
        return Err(E::Structure);
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    let mut day = field(&s[6..8]);
    if day > 40 {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    if is_month_day(field(&s[8..10]), day) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0071014501800001"), Err(E::Structure));
}
