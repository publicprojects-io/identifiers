// ==== costa-rica-cedula-de-identidad
// COMPACT: keeps nothing but digits; the written form P-TTTT-AAAA is checked part by part
// EXAMPLE: "1-0613-0584"
/// A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
/// Written with dashes, each part is checked; written as one number, nine digits (or ten with a
/// leading zero) are required. There is no check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    check_digits(s, &[9, 10])?;
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    let s = if s.len() == 10 {
        s.strip_prefix('0').ok_or(E::Structure)?
    } else {
        s
    };
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if s.starts_with('0') { Err(E::Structure) } else { Ok(()) }
}
fn compact(value: &str) -> String {
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    let parts: Vec<&str> = value.trim().split('-').collect();
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if parts.len() == 3 && parts.iter().all(|p| is_digits(p)) && parts[0].len() == 1 && parts[1].len() <= 4 && parts[2].len() <= 4 {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        format!("{}{:0>4}{:0>4}", parts[0], parts[1], parts[2])
    } else {
        // Any other written form: just remove separators and let validate_compact judge it.
        strip_separators(value)
    }
}
// TESTS
#[test]
fn reads_the_dashed_form() {
    // The dashed form with short parts is zero-padded to nine digits.
    assert_eq!(compact("1-613-584"), "106130584");
    // That padded form is then accepted.
    assert_eq!(validate("1-613-584"), Ok(()));
    // The ten-digit form with a leading zero is accepted.
    assert_eq!(validate("0106130584"), Ok(()));
    // After the leading zero is dropped, province 0 remains, which does not exist.
    assert_eq!(validate("0006130584"), Err(E::Structure));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("10613058"), Err(E::Length));
}
