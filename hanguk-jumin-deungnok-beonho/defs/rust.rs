// ==== hanguk-jumin-deungnok-beonho
// EXAMPLE: "800101-1234567"
/// Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the
/// 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no
/// valid check digit, so the old check is not applied: only the date.
fn validate_compact(s: &str) -> Result<(), E> {
    // Digits only (else Characters), thirteen of them (else Length).
    check_digits(s, &[13])?;
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    let century = match s.as_bytes()[6] {
        b'9' | b'0' => 1800,
        b'1' | b'2' | b'5' | b'6' => 1900,
        _ => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if is_calendar_date(century + field(&s[0..2]), field(&s[2..4]), field(&s[4..6])) {
        Ok(())
    } else {
        Err(E::Date)
    }
}
// TESTS
#[test]
fn uses_the_century_digit() {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    assert_eq!(validate("000229-3000000"), Ok(()));
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    assert_eq!(validate("000229-1000000"), Err(E::Date));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("800101123456"), Err(E::Length));
}
