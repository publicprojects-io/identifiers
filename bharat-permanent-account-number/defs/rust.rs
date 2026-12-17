// ==== bharat-permanent-account-number
// EXAMPLE: "ABCPE1234F"
/// Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P
/// individual, C company, H Hindu undivided family, F firm, A association of persons, T trust,
/// B body of individuals, L local authority, J artificial juridical person, G government), the
/// first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose
/// algorithm is not published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // A PAN is exactly ten characters.
    if s.len() != 10 {
        return Err(E::Length);
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if !(is_upper(&s[..5]) && is_digits(&s[5..9]) && is_upper(&s[9..])) {
        return Err(E::Structure);
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    if "ABCFGHJLPT".contains(&s[3..4]) && field(&s[5..9]) != 0 { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("ABCPE1234"), Err(E::Length));
    assert_eq!(validate("ABCPE12345"), Err(E::Structure));
    assert_eq!(validate("ABCXE1234F"), Err(E::Structure));
    assert_eq!(validate("ABCPE0000F"), Err(E::Structure));
    assert_eq!(validate("ABCCE1234F"), Ok(()));
}
