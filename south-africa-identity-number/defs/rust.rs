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
