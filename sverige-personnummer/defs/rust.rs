// ==== sverige-personnummer
// COMPACT: also removes "+"
// EXAMPLE: "811218-9876"
/// Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
/// form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+"
/// that marks someone aged 100 or more is a separator here.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), ten or twelve of them (else Length).
    check_digits(s, &[10, 12])?;
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    let ten = if s.len() == 12 { &s[2..] } else { s };
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    let mm = field(&ten[2..4]);
    let mut dd = field(&ten[4..6]);
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if dd > 60 {
        dd -= 60;
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    let date_ok = if s.len() == 12 {
        is_calendar_date(field(&s[0..4]), mm, dd)
    } else {
        (1..=12).contains(&mm) && (1..=31).contains(&dd)
    };
    // An impossible date is reported as Date.
    if !date_ok {
        return Err(E::Date);
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    if luhn_valid(ten) { Ok(()) } else { Err(E::Checksum) }
}
fn compact(value: &str) -> String {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    strip_separators(value).replace('+', "")
}
// TESTS
#[test]
fn checks_plus_coordination_and_leap_years() {
    assert_eq!(validate("811218+9876"), Ok(()));
    assert_eq!(validate("811278-9873"), Ok(()));
    assert_eq!(validate("20000229-2399"), Ok(()));
    assert_eq!(validate("19000229-2399"), Err(E::Date));
    assert_eq!(validate("19811218-9877"), Err(E::Checksum));
}
