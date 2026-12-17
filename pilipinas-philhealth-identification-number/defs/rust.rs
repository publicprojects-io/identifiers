// ==== pilipinas-philhealth-identification-number
// EXAMPLE: "12-345678901-2"
/// Twelve digits. PhilHealth publishes no check-digit algorithm; a number is confirmed only
/// against its membership records.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    check_digits(s, &[12])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("12345678901"), Err(E::Length));
}
