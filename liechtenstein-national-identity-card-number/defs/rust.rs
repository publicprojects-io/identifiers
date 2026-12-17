// ==== liechtenstein-national-identity-card-number
// EXAMPLE: "ID022143586"
/// Two upper-case letters followed by digits: eight by the published format, nine in the
/// published example (ID022143586), so both are accepted. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    letters_then_digits(s, 2, 8).or_else(|_| letters_then_digits(s, 2, 9))
}
/// Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
/// a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
/// `Length`, and letters and digits in the wrong places are `Structure`.
fn letters_then_digits(s: &str, letters: usize, digits: usize) -> Result<(), E> {
    // Reject anything outside digits and upper-case letters first.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The total length is fixed by the layout.
    if s.len() != letters + digits {
        return Err(E::Length);
    }
    // The prefix must be all letters and the rest all digits.
    if is_upper(&s[..letters]) && is_digits(&s[letters..]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("ID0221435860"), Err(E::Length));
    assert_eq!(validate("0D022143586"), Err(E::Structure));
}
