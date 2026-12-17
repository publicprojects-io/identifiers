// ==== romania-cod-numeric-personal
// EXAMPLE: "1800101221144"
/// Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52)
/// and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A
/// resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6
/// the 2000s); a foreign resident's (7, 8, 9) is not encoded.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly thirteen (else Length).
    check_digits(s, &[13])?;
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    let d = digits_of(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if d[0] == 0 {
        return Err(E::Structure);
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    let county = field(&s[7..9]);
    if !((1..=46).contains(&county) || county == 51 || county == 52) {
        return Err(E::Structure);
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    let month = field(&s[3..5]);
    let day = field(&s[5..7]);
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    let century = match d[0] {
        1 | 2 => Some(1900),
        3 | 4 => Some(1800),
        5 | 6 => Some(2000),
        _ => None,
    };
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    let date_ok = match century {
        Some(c) => is_calendar_date(c + field(&s[1..3]), month, day),
        None => is_month_day(month, day),
    };
    // An impossible date is reported as Date.
    if !date_ok {
        return Err(E::Date);
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    let remainder = weighted_sum(&d, &[2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    if (if remainder == 10 { 1 } else { remainder }) == d[12] {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn checks_counties_foreigners_and_remainder_ten() {
    assert_eq!(validate("5000229510010"), Ok(()));
    assert_eq!(validate("7990229010012"), Ok(()));
    assert_eq!(validate("1800101010041"), Ok(()));
    assert_eq!(validate("0800101221144"), Err(E::Structure));
    assert_eq!(validate("1800101471144"), Err(E::Structure));
    assert_eq!(validate("3000229010010"), Err(E::Date));
    assert_eq!(validate("1800101221145"), Err(E::Checksum));
}
