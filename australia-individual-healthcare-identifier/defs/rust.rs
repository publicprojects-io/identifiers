// ==== australia-individual-healthcare-identifier
// EXAMPLE: "8003 6087 6543 2109"
/// Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.
fn validate_compact(s: &str) -> Result<(), E> {
    // An IHI is sixteen digits, in the same format as a card number.
    check_digits(s, &[16])?;
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if !s.starts_with("800360") {
        return Err(E::Structure);
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    if luhn_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("800360876543210"), Err(E::Length));
    assert_eq!(validate("0003608765432109"), Err(E::Structure));
    assert_eq!(validate("8003600765432109"), Err(E::Checksum));
}
