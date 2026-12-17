// ==== ecuador-cedula-de-identidad
// EXAMPLE: "1710034065"
/// Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights
/// 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // A cédula is exactly ten digits.
    check_digits(s, &[10])?;
    let d = digits_of(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    let province = field(&s[0..2]);
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if !((1..=24).contains(&province) || province == 30) || d[2] > 5 {
        return Err(E::Structure);
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    let sum: u32 = d[..9]
        .iter()
        .enumerate()
        .map(|(i, n)| {
            // Even positions (first, third, ...) are doubled; odd positions are kept.
            let product = n * if i % 2 == 0 { 2 } else { 1 };
            // Reduce a product of 10 to 18 to its digit sum.
            if product > 9 { product - 9 } else { product }
        })
        .sum();
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    if (10 - sum % 10) % 10 == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_province_abroad_and_person_digit() {
    assert_eq!(validate("1710034065"), Ok(()));
    assert_eq!(validate("3010034068"), Ok(()));
    assert_eq!(validate("2510034065"), Err(E::Structure));
    assert_eq!(validate("1760034065"), Err(E::Structure));
    assert_eq!(validate("1710034066"), Err(E::Checksum));
}
