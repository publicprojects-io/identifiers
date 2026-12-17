// ==== bharat-ayushman-bharat-health-account-number
// EXAMPLE: "12-3456-7890-1234"
/// Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA)
/// number issued by the National Health Authority. No check-digit algorithm is published, so
/// only the length and the digits are checked. Not the ABHA address (name@abdm).
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: fourteen digits. No check digit is applied because none is published.
    check_digits(s, &[14])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1234567890123"), Err(E::Length));
}
