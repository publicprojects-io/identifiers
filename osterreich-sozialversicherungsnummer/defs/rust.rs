// ==== osterreich-sozialversicherungsnummer
// EXAMPLE: "1237 010180"
/// Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth
/// DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a
/// remainder of 10 is never issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten (else Length).
    check_digits(s, &[10])?;
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    let d = digits_of(s);
    // Serial numbers never start with 0 (Structure).
    if d[0] == 0 {
        return Err(E::Structure);
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if !is_month_day(field(&s[6..8]), field(&s[4..6])) {
        return Err(E::Date);
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    let remainder = weighted_sum(&d, &[3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    if remainder != 10 && remainder == d[3] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0237010180"), Err(E::Structure));
}
