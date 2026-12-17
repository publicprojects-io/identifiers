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
