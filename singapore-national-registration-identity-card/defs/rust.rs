// ==== singapore-national-registration-identity-card
// EXAMPLE: "S1234567D"
/// A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
/// digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked
/// up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if !matches!(b[0], b'S' | b'T' | b'F' | b'G') || !is_digits(&s[1..8]) || !b[8].is_ascii_uppercase() {
        return Err(E::Structure);
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    let offset = if matches!(b[0], b'T' | b'G') { 4 } else { 0 };
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    let sum = weighted_sum(&digits_of(&s[1..8]), &[2, 7, 6, 5, 4, 3, 2]) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    let table: &[u8] = if matches!(b[0], b'S' | b'T') { b"JZIHGFEDCBA" } else { b"XWUTRQPNMLK" };
    // The looked-up letter must equal the ninth character, else Checksum.
    if table[usize::try_from(sum % 11).unwrap_or(0)] == b[8] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("S1234567"), Err(E::Length));
    assert_eq!(validate("01234567D"), Err(E::Structure));
    assert_eq!(validate("F1234567D"), Err(E::Checksum));
}
