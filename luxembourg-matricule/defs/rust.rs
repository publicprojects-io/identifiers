// ==== luxembourg-matricule
// EXAMPLE: "1893 1201 05732"
/// Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over
/// the first eleven digits, and a Verhoeff check digit over the same eleven digits.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly thirteen (else Length).
    check_digits(s, &[13])?;
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if !is_calendar_date(field(&s[0..4]), field(&s[4..6]), field(&s[6..8])) {
        return Err(E::Date);
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    let luhn = luhn_valid(&s[..12]);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    let verhoeff = verhoeff_valid(&format!("{}{}", &s[..11], &s[12..]));
    // Both check digits must hold; either failing is Checksum.
    if luhn && verhoeff { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn rejects_each_check_digit() {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    assert_eq!(validate("1893120105742"), Err(E::Checksum));
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    assert_eq!(validate("1893120105733"), Err(E::Checksum));
    // Month 13 does not exist, so the date rule fires before either check digit.
    assert_eq!(validate("1893130105732"), Err(E::Date));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("189312010573"), Err(E::Length));
}
