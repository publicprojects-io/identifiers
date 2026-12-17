// ==== ellada-dematerialised-securities-system
// EXAMPLE: "1234567890"
/// Ten digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: ten digits. No check digit is applied because none is published.
    check_digits(s, &[10])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456789"), Err(E::Length));
}
