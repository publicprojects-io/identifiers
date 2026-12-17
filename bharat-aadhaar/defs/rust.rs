// ==== bharat-aadhaar
// EXAMPLE: "2341 2341 2346"
/// Twelve digits, the first 2 to 9, the last a Verhoeff check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // An Aadhaar number is always twelve digits.
    check_digits(s, &[12])?;
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if s.starts_with('0') || s.starts_with('1') {
        return Err(E::Structure);
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    if verhoeff_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn rejects_a_leading_one_and_a_wrong_check() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    assert_eq!(validate("1341 2341 2346"), Err(E::Structure));
    // The example number with its last digit changed fails the Verhoeff check.
    assert_eq!(validate("2341 2341 2345"), Err(E::Checksum));
}
