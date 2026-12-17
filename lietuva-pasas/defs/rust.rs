// ==== lietuva-pasas
// EXAMPLE: "12345678"
/// Eight digits, for a passport or an identity card. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: eight digits. No check digit is applied because none is published.
    check_digits(s, &[8])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1234567"), Err(E::Length));
}
