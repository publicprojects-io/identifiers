// ==== colombia-cedula-de-ciudadania
// EXAMPLE: "1.020.304.050"
/// Six to ten digits, usually written with dots as thousands separators. There is no check
/// digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    check_digits(s, &[6, 7, 8, 9, 10])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("10203040500"), Err(E::Length));
}
