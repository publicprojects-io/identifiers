// ==== united-states-social-security-number
// EXAMPLE: "123-45-6789"
/// Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an
/// area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.
fn validate_compact(s: &str) -> Result<(), E> {
    // An SSN is nine digits.
    check_digits(s, &[9])?;
    // Digits 1-3 are the area number.
    let area = field(&s[..3]);
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if area == 0 || area == 666 || area >= 900 || &s[3..5] == "00" || &s[5..] == "0000" {
        return Err(E::Structure);
    }
    Ok(())
}
// TESTS
#[test]
fn checks_excluded_area_group_and_serial() {
    assert_eq!(validate("123-45-6789"), Ok(()));
    assert_eq!(validate("000-45-6789"), Err(E::Structure));
    assert_eq!(validate("666-45-6789"), Err(E::Structure));
    assert_eq!(validate("900-45-6789"), Err(E::Structure));
    assert_eq!(validate("123-00-6789"), Err(E::Structure));
    assert_eq!(validate("123-45-0000"), Err(E::Structure));
}
