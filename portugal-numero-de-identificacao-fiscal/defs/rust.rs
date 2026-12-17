// ==== portugal-numero-de-identificacao-fiscal
// EXAMPLE: "123456789"
/// Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that
/// is 10 or 11.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly nine (else Length).
    check_digits(s, &[9])?;
    // Digit values: d[0..8] the number, d[8] the check digit.
    let d = digits_of(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    let check = 11 - weighted_sum(&d, &[9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    if (if check >= 10 { 0 } else { check }) == d[8] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_ten_and_eleven_map_to_zero() {
    assert_eq!(validate("123456789"), Ok(()));
    assert_eq!(validate("200000080"), Ok(()));
    assert_eq!(validate("200000020"), Ok(()));
    assert_eq!(validate("123456780"), Err(E::Checksum));
}
