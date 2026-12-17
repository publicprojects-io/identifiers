// ==== slovenija-emso
// EXAMPLE: "0101006500006"
/// Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999
/// above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo
/// 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly thirteen (else Length).
    check_digits(s, &[13])?;
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    let d = digits_of(s);
    // Positions 5-7 are the last three digits of the year of birth.
    let yyy = field(&s[4..7]);
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    let year = if yyy < 100 { 2000 + yyy } else { 1000 + yyy };
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if !is_calendar_date(year, field(&s[2..4]), field(&s[0..2])) {
        return Err(E::Date);
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    let check = match 11 - weighted_sum(&d, &[7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11 {
        11 => 0,
        n => n,
    };
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    if check != 10 && check == d[12] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_millennium_year_and_unissued_ten() {
    assert_eq!(validate("2902000500004"), Ok(()));
    assert_eq!(validate("0101006500030"), Ok(()));
    assert_eq!(validate("0101006500090"), Err(E::Checksum));
    assert_eq!(validate("2902900500004"), Err(E::Date));
}
