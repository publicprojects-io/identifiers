// ==== lietuva-asmens-kodas
// EXAMPLE: "33309240064"
/// Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for
/// the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same
/// two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    let d = digits_of(s);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if !(1..=6).contains(&d[0]) {
        return Err(E::Structure);
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    let century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[1..3]), field(&s[3..5]), field(&s[5..7])) {
        return Err(E::Date);
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    let mut check = weighted_sum(&d, &[1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if check == 10 {
        check = weighted_sum(&d, &[3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If that is 10 as well, the check digit is 0.
        if check == 10 {
            check = 0;
        }
    }
    // The eleventh digit must match; otherwise Checksum.
    if check == d[10] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("03309240064"), Err(E::Structure));
    assert_eq!(validate("33319240064"), Err(E::Date));
    assert_eq!(validate("13309240064"), Err(E::Checksum));
}
