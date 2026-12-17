// ==== sakartvelo-piradi-nomeri
// EXAMPLE: "01001012345"
/// Eleven digits, the personal number: an administrative-unit code, a check digit, a
/// territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the
/// check-digit formula is not published, so only the length and the digits are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    check_digits(s, &[11])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0100101234"), Err(E::Length));
}
