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
