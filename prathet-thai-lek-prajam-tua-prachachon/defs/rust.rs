// ==== prathet-thai-lek-prajam-tua-prachachon
// EXAMPLE: "1-1017-00203-51-4"
/// Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11)
/// modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    check_digits(s, &[13])?;
    let d = digits_of(s);
    // The first twelve digits are weighted 13 down to 2 from the left.
    let sum = weighted_sum(&d, &[13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    if (11 - sum % 11) % 10 == d[12] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0101700203514"), Err(E::Checksum));
}
