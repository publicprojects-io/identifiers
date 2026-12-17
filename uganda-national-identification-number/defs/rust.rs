// ==== uganda-national-identification-number
// EXAMPLE: "CM90123456ABCD"
/// Fourteen characters issued by the National Identification and Registration Authority: two
/// letters (such as CM or CF, citizen male or female), eight digits beginning with the last two
/// digits of the year of birth, and four letters or digits. No check algorithm is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // A NIN is exactly fourteen characters.
    if s.len() != 14 {
        return Err(E::Length);
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if is_upper(&s[..2]) && is_digits(&s[2..10]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("CM90123456ABC"), Err(E::Length));
    assert_eq!(validate("C190123456ABCD"), Err(E::Structure));
    assert_eq!(validate("CM9012345AABCD"), Err(E::Structure));
    assert_eq!(validate("CF85012345678X"), Ok(()));
}
