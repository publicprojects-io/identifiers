// ==== belgique-numero-de-registre-national
// EXAMPLE: "85.07.30-033.28"
/// Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit
/// check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for
/// someone born in 2000 or later. The century is not written, so both are tried. A month or
/// day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis
/// number. A serial of 000 is never issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    let month = field(&s[2..4]);
    let day = field(&s[4..6]);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if month > 12 && !(20..=32).contains(&month) && !(40..=52).contains(&month) {
        return Err(E::Date);
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if day > 31 {
        return Err(E::Date);
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if field(&s[6..9]) == 0 {
        return Err(E::Structure);
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    let check = number(&s[9..]);
    let base = number(&s[..9]);
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    let expected = |n: u64| 97 - (n % 97);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if check == expected(base) || check == expected(2_000_000_000 + base) {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("20.01.01-001.37"), Ok(()));
}

#[test]
fn checks_century_bis_months_and_serial() {
    assert_eq!(validate("00.01.01-001.05"), Ok(()));
    assert_eq!(validate("85.27.30-033.71"), Ok(()));
    assert_eq!(validate("85.47.30-033.17"), Ok(()));
    assert_eq!(validate("85.00.00-001.38"), Ok(()));
    assert_eq!(validate("85.13.01-001.00"), Err(E::Date));
    assert_eq!(validate("85.07.30-000.61"), Err(E::Structure));
    assert_eq!(validate("85.07.30-033.29"), Err(E::Checksum));
}
