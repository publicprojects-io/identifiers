// ==== latvija-personas-kods
// EXAMPLE: "161175-19997"
/// Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An
/// older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a
/// serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the
/// first ten digits) modulo 11 modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if s.starts_with("32") {
        return Ok(());
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    let d = digits_of(s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if d[6] > 2 {
        return Err(E::Structure);
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    let century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[4..6]), field(&s[2..4]), field(&s[0..2])) {
        return Err(E::Date);
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    let sum = i64::from(weighted_sum(&d, &[1, 6, 3, 7, 9, 10, 5, 8, 4, 2]));
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    let check = (1101 - sum).rem_euclid(11) % 10;
    // The eleventh digit must match; otherwise Checksum.
    if check == i64::from(d[10]) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_modern_prefix_and_legacy_century() {
    assert_eq!(validate("32009999999"), Ok(()));
    assert_eq!(validate("290200-20017"), Ok(()));
    assert_eq!(validate("290200-00017"), Err(E::Date));
    assert_eq!(validate("161175-39997"), Err(E::Structure));
    assert_eq!(validate("161175-19998"), Err(E::Checksum));
}
