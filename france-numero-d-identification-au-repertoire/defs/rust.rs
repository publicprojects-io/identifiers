// ==== france-numero-d-identification-au-repertoire
// COMPACT: also upper-cases nothing; Corsica's 2A and 2B must be upper case
// EXAMPLE: "2 55 08 14 168 025 38"
/// Fifteen characters: a thirteen-character body (sex, birth year and month, department,
/// commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the
/// body modulo 97, with 2A read as 19 and 2B as 18.
fn validate_compact(s: &str) -> Result<(), E> {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if s.is_empty() || !s.bytes().all(|b| b.is_ascii_digit() || b == b'A' || b == b'B') {
        return Err(E::Characters);
    }
    // Thirteen-character body plus a two-digit key.
    if s.len() != 15 {
        return Err(E::Length);
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    let department = &s[5..7];
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if !is_digits(&s[..5])
        || !(is_digits(department) || department == "2A" || department == "2B")
        || !is_digits(&s[7..])
    {
        return Err(E::Structure);
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    let body = s[..13].replace("2A", "19").replace("2B", "18");
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if u64::from(97 - modulo(&body, 97)) == number(&s[13..]) {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("A55081416802538"), Err(E::Structure));
    assert_eq!(validate("055081416802538"), Err(E::Checksum));
}
