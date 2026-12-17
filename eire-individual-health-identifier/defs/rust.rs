// ==== eire-individual-health-identifier
// EXAMPLE: "1234567890"
/// Ten digits. The Health Service Executive does not publish a check algorithm.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    check_digits(s, &[10])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456789"), Err(E::Length));
}
