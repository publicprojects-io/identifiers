// ==== iran-kod-e-melli
// EXAMPLE: "0499370899"
/// Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down
/// to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).
fn validate_compact(s: &str) -> Result<(), E> {
    // A national code is ten digits (the first three identify the issuing office).
    check_digits(s, &[10])?;
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if s.bytes().all(|b| b == s.as_bytes()[0]) {
        return Err(E::Structure);
    }
    let d = digits_of(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    let remainder = weighted_sum(&d, &[10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    let check = if remainder < 2 { remainder } else { 11 - remainder };
    // The tenth digit must equal the computed check, else Checksum.
    if check == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_repeated_digits_and_low_remainders() {
    assert_eq!(validate("0499370899"), Ok(()));
    assert_eq!(validate("0499370090"), Ok(()));
    assert_eq!(validate("0499370041"), Ok(()));
    assert_eq!(validate("1111111111"), Err(E::Structure));
    assert_eq!(validate("0499370890"), Err(E::Checksum));
}
