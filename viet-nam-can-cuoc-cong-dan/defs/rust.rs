// ==== viet-nam-can-cuoc-cong-dan
// EXAMPLE: "001 0 80 123456"
/// Twelve digits: a three-digit province or country code, a sex-and-century digit, the last
/// two digits of the year of birth, and six random digits. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: twelve digits. No check digit is applied because none is published.
    check_digits(s, &[12])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("00108012345"), Err(E::Length));
}
