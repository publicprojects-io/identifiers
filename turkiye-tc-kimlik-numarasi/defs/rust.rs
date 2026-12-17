// ==== turkiye-tc-kimlik-numarasi
// EXAMPLE: "10000000146"
/// Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7
/// minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten
/// modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Numbers are never issued with a leading zero (Structure).
    if s.starts_with('0') {
        return Err(E::Structure);
    }
    // Signed digit values, because the first check subtracts and can go negative.
    let d: Vec<i64> = digits_of(s).into_iter().map(i64::from).collect();
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    let odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    let even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if (odd * 7 - even).rem_euclid(10) != d[9] {
        return Err(E::Checksum);
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    if d[..10].iter().sum::<i64>() % 10 == d[10] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("00000000146"), Err(E::Structure));
    assert_eq!(validate("20000000146"), Err(E::Checksum));
}
