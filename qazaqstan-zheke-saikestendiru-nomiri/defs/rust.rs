// ==== qazaqstan-zheke-saikestendiru-nomiri
// EXAMPLE: "950101300016"
/// Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s,
/// 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11
/// modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never
/// issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // An IIN is twelve digits.
    check_digits(s, &[12])?;
    let d = digits_of(s);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if !(1..=6).contains(&d[6]) {
        return Err(E::Structure);
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    let century = 1800 + (d[6] - 1) / 2 * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if !is_calendar_date(century + field(&s[0..2]), field(&s[2..4]), field(&s[4..6])) {
        return Err(E::Date);
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    let mut check = weighted_sum(&d, &[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if check == 10 {
        check = weighted_sum(&d, &[3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    if check != 10 && check == d[11] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("050101300016"), Err(E::Checksum));
}
