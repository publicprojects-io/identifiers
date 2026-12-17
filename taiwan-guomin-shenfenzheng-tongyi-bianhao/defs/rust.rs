// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
// EXAMPLE: "A123456789"
/// A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
/// letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
/// eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only upper-case letters and digits occur; anything else is Characters.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // One letter and nine digits: ten characters.
    if s.len() != 10 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if !b[0].is_ascii_uppercase() || !matches!(b[1], b'1' | b'2' | b'8' | b'9') || !is_digits(&s[1..]) {
        return Err(E::Structure);
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    let letters = b"ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    let code = u32::try_from(letters.iter().position(|&c| c == b[0]).unwrap_or(0)).unwrap_or(0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    let d = digits_of(&s[1..]);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    let sum = code / 10 + code % 10 * 9 + weighted_sum(&d, &[8, 7, 6, 5, 4, 3, 2, 1]) + d[8];
    // The total must be a multiple of 10, else Checksum.
    if sum.is_multiple_of(10) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0123456789"), Err(E::Structure));
    assert_eq!(validate("B123456789"), Err(E::Checksum));
}
