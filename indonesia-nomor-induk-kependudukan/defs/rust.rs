// ==== indonesia-nomor-induk-kependudukan
// EXAMPLE: "3171 0145 0180 0001"
/// Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for
/// a woman, and a four-digit sequence. No published check digit, so the date is the only other
/// rule.
fn validate_compact(s: &str) -> Result<(), E> {
    // A NIK is sixteen digits.
    check_digits(s, &[16])?;
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if s.starts_with("00") {
        return Err(E::Structure);
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    let mut day = field(&s[6..8]);
    if day > 40 {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    if is_month_day(field(&s[8..10]), day) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0071014501800001"), Err(E::Structure));
}
