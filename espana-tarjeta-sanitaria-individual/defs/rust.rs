// ==== espana-tarjeta-sanitaria-individual
// EXAMPLE: "BBBB12345678"
/// Upper-case letters and digits. Each regional health service issues its own layout (the
/// national CIP-SNS code is sixteen characters; regional codes are shorter), and no common
/// check is published, so only the characters and a length of 8 to 16 are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (8..=16).contains(&s.len()) { Ok(()) } else { Err(E::Length) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("00000000000000000000"), Err(E::Length));
}
