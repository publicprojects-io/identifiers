// ==== slovensko-rodne-cislo
// EXAMPLE: "736028/5163"
/// YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole
/// number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up
/// to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of
/// a day ran out.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    check_digits(s, &[9, 10])?;
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    let yy = field(&s[0..2]);
    let mut month = field(&s[2..4]);
    let day = field(&s[4..6]);
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if s.len() == 9 && yy >= 54 {
        return Err(E::Structure);
    }
    // Women have 50 added to the month; remove it.
    if month > 50 {
        month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if month > 20 {
        month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    let year = if s.len() == 10 && yy < 54 { 2000 + yy } else { 1900 + yy };
    // The full date must exist in that year (else Date).
    if !is_calendar_date(year, month, day) {
        return Err(E::Date);
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if s.len() == 9 {
        return Ok(());
    }
    // Positions 1-9 and the check digit in position 10.
    let first9 = number(&s[..9]);
    let check = number(&s[9..]);
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if number(s).is_multiple_of(11) || (first9 % 11 == 10 && check == 0) {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn checks_nine_digit_overflow_month_and_mod11() {
    assert_eq!(validate("530101/123"), Ok(()));
    assert_eq!(validate("540101/123"), Err(E::Structure));
    assert_eq!(validate("047101/0012"), Ok(()));
    assert_eq!(validate("800101/0040"), Ok(()));
    assert_eq!(validate("010229/0016"), Err(E::Date));
    assert_eq!(validate("736028/5164"), Err(E::Checksum));
}
