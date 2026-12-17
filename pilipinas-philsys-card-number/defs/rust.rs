// ==== pilipinas-philsys-card-number
// EXAMPLE: "1234-5678-9012-3456"
/// Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the
/// front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN).
/// It encodes nothing about the holder and no check digit is published. Do not collect the PSN.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: sixteen digits. No check digit is applied because none is published.
    check_digits(s, &[16])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456789012"), Err(E::Length));
}
