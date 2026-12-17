// ==== al-kuwayt-al-raqm-al-madani
// EXAMPLE: "290011501239"
/// Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as
/// YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10
/// 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The
/// Public Authority for Civil Information does not publish the weights; they are the ones
/// community validators agree on, so a checksum failure deserves a second look.
fn validate_compact(s: &str) -> Result<(), E> {
    // A Civil ID number is twelve digits.
    check_digits(s, &[12])?;
    let d = digits_of(s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if !(2..=3).contains(&d[0]) {
        return Err(E::Structure);
    }
    // Map 2 to 1900 and 3 to 2000.
    let century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if !is_calendar_date(century + field(&s[1..3]), field(&s[3..5]), field(&s[5..7])) {
        return Err(E::Date);
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    let check = 11 - weighted_sum(&d, &[2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if check < 10 && check == d[11] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("29001150123"), Err(E::Length));
    assert_eq!(validate("190011501239"), Err(E::Structure));
    assert_eq!(validate("290013501239"), Err(E::Date));
    assert_eq!(validate("290011501238"), Err(E::Checksum));
    assert_eq!(validate("290011501247"), Ok(()));
    assert_eq!(validate("000000000027"), Err(E::Structure));
}
