// ==== espana-codigo-de-identificacion-fiscal
// EXAMPLE: "12345678Z"
/// Eight digits and a control letter: the number modulo 23 looked up in
/// TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a
/// foreigner's NIE and a company's CIF have other shapes and are not covered.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Eight digits plus one letter: nine characters (else Length).
    if s.len() != 9 {
        return Err(E::Length);
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if !is_digits(&s[..8]) || !s.as_bytes()[8].is_ascii_uppercase() {
        return Err(E::Structure);
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    let table = b"TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    let index = usize::try_from(number(&s[..8]) % 23).unwrap_or(0);
    // Position 9 must be that letter; otherwise Checksum.
    if table[index] == s.as_bytes()[8] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("99111222J"), Ok(()));
    assert_eq!(validate("99111222M"), Err(E::Checksum));
}
