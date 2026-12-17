// ==== united-kingdom-national-insurance-number
// EXAMPLE: "AB 12 34 56 C"
/// Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit;
/// the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the
/// prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    let first_ok = |c: u8| c.is_ascii_uppercase() && !b"DFIQUV".contains(&c);
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    let shape = first_ok(b[0])
        && first_ok(b[1])
        && b[1] != b'O'
        && is_digits(&s[2..8])
        && (b'A'..=b'D').contains(&b[8]);
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if !shape || ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"].contains(&&s[..2]) {
        return Err(E::Structure);
    }
    // There is no check digit, so the shape is all that can be verified.
    Ok(())
}
// TESTS
#[test]
fn covers_prose_example() {
    assert_eq!(validate("AB123456A"), Ok(()));
}
