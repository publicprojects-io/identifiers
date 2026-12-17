// ==== schweiz-ahv-nummer
// EXAMPLE: "756.9217.0769.85"
/// Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly thirteen (else Length).
    check_digits(s, &[13])?;
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if !s.starts_with("756") {
        return Err(E::Structure);
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    let d = digits_of(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    let sum: u32 = d[..12]
        .iter()
        .enumerate()
        .map(|(i, n)| n * if i % 2 == 0 { 1 } else { 3 })
        .sum();
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    if (10 - sum % 10) % 10 == d[12] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_country_prefix_and_ean13() {
    assert_eq!(validate("756.9217.0706.00"), Ok(()));
    assert_eq!(validate("755.9217.0769.85"), Err(E::Structure));
    assert_eq!(validate("756.9217.0769.84"), Err(E::Checksum));
}
