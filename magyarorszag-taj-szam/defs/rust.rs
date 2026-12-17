// ==== magyarorszag-taj-szam
// EXAMPLE: "111 111 110"
/// Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly nine (else Length).
    check_digits(s, &[9])?;
    // Digit values: d[0..8] the serial, d[8] the check digit.
    let d = digits_of(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if weighted_sum(&d, &[3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8] {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn checks_alternating_three_seven_weights() {
    assert_eq!(validate("111 111 110"), Ok(()));
    assert_eq!(validate("123 456 788"), Ok(()));
    assert_eq!(validate("111 111 111"), Err(E::Checksum));
}
