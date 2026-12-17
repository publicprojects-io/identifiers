// ==== hong-kong-identity-card
// COMPACT: also removes the brackets around the check digit
// EXAMPLE: "A123456(3)"
/// One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a
/// single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus
/// the sum modulo 11 (10 is A, 11 is 0).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The number of leading letters: one for most cards, two for some later series.
    let letters = s.bytes().take_while(u8::is_ascii_uppercase).count();
    let b = s.as_bytes();
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    let shape = (1..=2).contains(&letters)
        && b.len() == letters + 7
        && is_digits(&s[letters..letters + 6])
        && (b[b.len() - 1].is_ascii_digit() || b[b.len() - 1] == b'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if !shape {
        return Err(if (8..=9).contains(&b.len()) { E::Structure } else { E::Length });
    }
    // Letter values: A is 10 through Z at 35.
    let letter = |c: u8| u32::from(c - b'A') + 10;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. b[letters - 1] is the last
    // letter.
    let mut values = vec![if letters == 1 { 36 } else { letter(b[0]) }, letter(b[letters - 1])];
    // Then the six digits, giving eight values in all.
    values.extend(digits_of(&s[letters..letters + 6]));
    // The eight values are weighted 9 down to 2 from the left.
    let sum = weighted_sum(&values, &[9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    let expected = match 11 - sum % 11 {
        11 => b'0',
        10 => b'A',
        n => b'0' + u8::try_from(n).unwrap_or(0),
    };
    // The computed character must equal the last character, else Checksum.
    if expected == b[b.len() - 1] { Ok(()) } else { Err(E::Checksum) }
}
fn compact(value: &str) -> String {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    strip_separators(value).replace(['(', ')'], "")
}
// TESTS
#[test]
fn checks_one_and_two_letter_prefixes() {
    assert_eq!(validate("A123456(3)"), Ok(()));
    assert_eq!(validate("AB123402(A)"), Ok(()));
    assert_eq!(validate("A123404(0)"), Ok(()));
    assert_eq!(validate("ABC12345(6)"), Err(E::Structure));
    assert_eq!(validate("A123456(B)"), Err(E::Structure));
    assert_eq!(validate("A123456(4)"), Err(E::Checksum));
}
