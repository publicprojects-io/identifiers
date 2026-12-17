// ==== libya-al-raqm-al-watani
// EXAMPLE: "119800012345"
/// Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit
/// year of birth, a six-digit serial within that year and sex, and a check digit whose
/// algorithm is not published.
fn validate_compact(s: &str) -> Result<(), E> {
    // A national number is twelve digits.
    check_digits(s, &[12])?;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if !matches!(s.as_bytes()[0], b'1' | b'2') {
        return Err(E::Structure);
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    if (1900..=2099).contains(&field(&s[1..5])) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("11980001234"), Err(E::Length));
    assert_eq!(validate("319800012345"), Err(E::Structure));
    assert_eq!(validate("118800012345"), Err(E::Structure));
    assert_eq!(validate("220050012345"), Ok(()));
}
