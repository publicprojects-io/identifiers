// ==== nederland-burgerservice-nummer
// EXAMPLE: "111222333"
/// Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly nine (else Length).
    check_digits(s, &[9])?;
    // Signed digit values, because the last digit has a negative weight.
    let d: Vec<i64> = digits_of(s).into_iter().map(i64::from).collect();
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    let sum: i64 = d.iter().zip([9, 8, 7, 6, 5, 4, 3, 2, -1]).map(|(a, w)| a * w).sum();
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    if sum % 11 == 0 && sum != 0 { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_elfproef_and_rejects_all_zeros() {
    assert_eq!(validate("111222333"), Ok(()));
    assert_eq!(validate("000000000"), Err(E::Checksum));
    assert_eq!(validate("111222334"), Err(E::Checksum));
}
