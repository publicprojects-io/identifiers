// ==== united-kingdom-national-health-service-number
// EXAMPLE: "943 476 5919"
/// Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to
/// 2. A remainder that would give check digit 10 is never issued, so it is invalid.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    check_digits(s, &[10])?;
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    let d = digits_of(s);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    let remainder = weighted_sum(&d, &[10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    let check = if remainder == 0 { 0 } else { 11 - remainder };
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if check == 10 || check != d[9] {
        return Err(E::Checksum);
    }
    // All rules passed.
    Ok(())
}
// TESTS
#[test]
fn checks_modulus11_and_unissued_ten() {
    assert_eq!(validate("9434765080"), Ok(()));
    assert_eq!(validate("9434765030"), Err(E::Checksum));
    assert_eq!(validate("9434765918"), Err(E::Checksum));
}
