// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
// EXAMPLE: "1400057421"
/// Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit,
/// a six-digit serial, a check digit whose algorithm is not published, and a last digit that is
/// 1 for a legal person and 2 for a natural person.
fn validate_compact(s: &str) -> Result<(), E> {
    // A VOEN is ten digits.
    check_digits(s, &[10])?;
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if matches!(s.as_bytes()[9], b'1' | b'2') { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("140005742"), Err(E::Length));
    assert_eq!(validate("1400057423"), Err(E::Structure));
    assert_eq!(validate("1525855852"), Ok(()));
}
