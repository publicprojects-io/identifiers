// ==== peru-documento-nacional-de-identidad
// EXAMPLE: "10117410-2"
/// Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r
/// the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`;
/// either is accepted.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Eight digits alone, or eight digits plus the check character.
    if s.len() != 8 && s.len() != 9 {
        return Err(E::Length);
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if !is_digits(&s[..8]) {
        return Err(E::Characters);
    }
    // Without the optional check character there is nothing more to verify.
    if s.len() == 8 {
        return Ok(());
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    let r = usize::try_from(weighted_sum(&digits_of(&s[..8]), &[3, 2, 7, 6, 5, 4, 3, 2]) % 11).unwrap_or(0);
    let check = s.as_bytes()[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if b"65432110987"[r] == check || b"KJIHGFEDCBA"[r] == check { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn accepts_with_or_without_the_check_character() {
    // The bare eight-digit number has no check to fail.
    assert_eq!(validate("10117410"), Ok(()));
    // The letter form of the check character is accepted (G pairs with digit 2).
    assert_eq!(validate("10117410-G"), Ok(()));
    // A wrong check digit is rejected.
    assert_eq!(validate("10117410-3"), Err(E::Checksum));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1011741020"), Err(E::Length));
}
