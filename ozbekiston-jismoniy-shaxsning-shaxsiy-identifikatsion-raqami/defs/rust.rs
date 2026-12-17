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
