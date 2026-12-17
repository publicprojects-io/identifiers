// ==== malta-passport-number
// EXAMPLE: "1234567"
/// Seven digits, issued by the Civil Registration Directorate. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: seven digits. No check digit is applied because none is published.
    check_digits(s, &[7])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456"), Err(E::Length));
}
