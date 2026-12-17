// ==== malaysia-kad-pengenalan
// EXAMPLE: "800101-14-5678"
/// Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the
/// date (its century is not encoded) is the only rule.
fn validate_compact(s: &str) -> Result<(), E> {
    // A MyKad number is twelve digits.
    check_digits(s, &[12])?;
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    if is_month_day(field(&s[2..4]), field(&s[4..6])) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn checks_month_day_and_leap_day() {
    assert_eq!(validate("800101-14-5678"), Ok(()));
    assert_eq!(validate("990229-14-5678"), Ok(()));
    assert_eq!(validate("800230-14-5678"), Err(E::Date));
}
