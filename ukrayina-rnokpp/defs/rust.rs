// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
// EXAMPLE: "3006321856"
/// Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    check_digits(s, &[10])?;
    // Signed integers, because the first weight is negative.
    let d: Vec<i64> = digits_of(s).into_iter().map(i64::from).collect();
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (zip stops after nine weights).
    let sum: i64 = d.iter().zip([-1, 5, 7, 9, 4, 6, 10, 5, 7]).map(|(a, w)| a * w).sum();
    // rem_euclid keeps the remainder in 0 to 10 even for a negative sum; then modulo 10 turns
    // 10 into 0. The result must equal the tenth digit, else Checksum.
    if sum.rem_euclid(11) % 10 == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("300632185"), Err(E::Length));
    assert_eq!(validate("0006321856"), Err(E::Checksum));
}
