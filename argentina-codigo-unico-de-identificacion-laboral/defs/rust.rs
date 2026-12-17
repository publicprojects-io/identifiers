// ==== argentina-codigo-unico-de-identificacion-laboral
// EXAMPLE: "20-12345678-6"
/// Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check
/// from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
fn validate_compact(s: &str) -> Result<(), E> {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    check_digits(s, &[11])?;
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if !["20", "23", "24", "27", "30", "33", "34"].contains(&&s[..2]) {
        return Err(E::Structure);
    }
    let d = digits_of(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    let check = match 11 - weighted_sum(&d, &[5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11 {
        11 => 0,
        n => n,
    };
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    if check != 10 && check == d[10] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("2012345678"), Err(E::Length));
    assert_eq!(validate("00123456786"), Err(E::Structure));
    assert_eq!(validate("30123456786"), Err(E::Checksum));
}
