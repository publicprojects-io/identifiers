// ==== qatar-al-raqm-al-shakhsi
// EXAMPLE: "28563412345"
/// Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for
/// the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit
/// serial. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // A QID is eleven digits.
    check_digits(s, &[11])?;
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if matches!(s.as_bytes()[0], b'2' | b'3') { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("2856341234"), Err(E::Length));
    assert_eq!(validate("18563412345"), Err(E::Structure));
}
