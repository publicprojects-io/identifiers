// ==== alba-community-health-index
// EXAMPLE: "010180 1238"
/// Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is
/// always allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine
/// with weights 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten of them (else Length).
    check_digits(s, &[10])?;
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if !is_month_day(field(&s[2..4]), field(&s[0..2])) {
        return Err(E::Date);
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    let d = digits_of(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    let remainder = weighted_sum(&d, &[10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 11 minus the remainder, with 11 written as 0.
    let check = if remainder == 0 { 0 } else { 11 - remainder };
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if check == 10 || check != d[9] {
        return Err(E::Checksum);
    }
    // Date and check digit are both valid.
    Ok(())
}
// TESTS
#[test]
fn rejects_wrong_check_and_bad_date() {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    assert_eq!(validate("0101801239"), Err(E::Checksum));
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    assert_eq!(validate("3201801238"), Err(E::Date));
    // Nine digits is one short of the required ten.
    assert_eq!(validate("010101001"), Err(E::Length));
}
