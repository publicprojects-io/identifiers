// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
// EXAMPLE: "21501199010012"
/// Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a
/// registration sign, a three-digit serial and a check digit whose algorithm is not published.
/// The same number is the individual's tax number (INN); a legal entity's begins with 0.
fn validate_compact(s: &str) -> Result<(), E> {
    // A personal identification number (PIN) is fourteen digits.
    check_digits(s, &[14])?;
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if !matches!(s.as_bytes()[0], b'1' | b'2') {
        return Err(E::Structure);
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if is_calendar_date(field(&s[5..9]), field(&s[3..5]), field(&s[1..3])) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("2150119901001"), Err(E::Length));
    assert_eq!(validate("01501199010012"), Err(E::Structure));
    assert_eq!(validate("23002199010012"), Err(E::Date));
    assert_eq!(validate("12902200050011"), Ok(()));
}
