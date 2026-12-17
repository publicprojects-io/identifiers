// ==== polska-numer-identyfikacji-podatkowej
// EXAMPLE: "123-456-32-18"
/// Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten (else Length).
    check_digits(s, &[10])?;
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    let d = digits_of(s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    let remainder = weighted_sum(&d, &[6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    if remainder != 10 && remainder == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0234563218"), Err(E::Checksum));
}
