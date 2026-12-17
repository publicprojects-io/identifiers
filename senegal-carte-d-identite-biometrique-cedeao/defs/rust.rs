// ==== senegal-carte-d-identite-biometrique-cedeao
// EXAMPLE: "1 01 19800115 12345 6"
/// Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male,
/// 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a
/// check digit whose algorithm is not published.
fn validate_compact(s: &str) -> Result<(), E> {
    // A card number is seventeen digits.
    check_digits(s, &[17])?;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if !matches!(s.as_bytes()[0], b'1' | b'2') {
        return Err(E::Structure);
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if is_calendar_date(field(&s[3..7]), field(&s[7..9]), field(&s[9..11])) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1011980011512345"), Err(E::Length));
    assert_eq!(validate("30119800115123456"), Err(E::Structure));
    assert_eq!(validate("10119800230123456"), Err(E::Date));
    assert_eq!(validate("21420000229000011"), Ok(()));
}
