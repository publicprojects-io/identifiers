// ==== yisrael-teudat-zehut
// EXAMPLE: "000000018"
/// Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's
/// digits added, the total divisible by 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // The full nine-digit form, including leading zeros, is required.
    check_digits(s, &[9])?;
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    let total: u32 = digits_of(s)
        .iter()
        .enumerate()
        .map(|(i, n)| {
            // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
            let product = n * if i % 2 == 0 { 1 } else { 2 };
            // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
            if product > 9 { product - 9 } else { product }
        })
        .sum();
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    if total.is_multiple_of(10) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_nine_digits_and_luhn() {
    assert_eq!(validate("000000018"), Ok(()));
    assert_eq!(validate("18"), Err(E::Length));
    assert_eq!(validate("000000019"), Err(E::Checksum));
}
