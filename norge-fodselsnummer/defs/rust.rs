// ==== norge-fodselsnummer
// EXAMPLE: "01010750160"
/// Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits
/// (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check
/// that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an
/// H-number adds 4 to the first digit of the month. The century comes from the individual
/// number and the year.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    let d = digits_of(s);
    // Positions 1-2 are the day and 3-4 the month of birth.
    let mut day = field(&s[0..2]);
    let mut month = field(&s[2..4]);
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if day > 40 {
        day -= 40;
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if month > 40 {
        month -= 40;
    }
    // Positions 5-6 are the year within the century.
    let yy = field(&s[4..6]);
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    let serial = field(&s[6..9]);
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    let century = if serial < 500 {
        1900
    } else if serial < 750 && yy >= 54 {
        1800
    } else if serial >= 900 && yy >= 40 {
        1900
    } else if yy < 40 {
        2000
    } else {
        return Err(E::Date);
    };
    // The resulting full date must exist, leap years included (else Date).
    if !is_calendar_date(century + yy, month, day) {
        return Err(E::Date);
    }
    // Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    // written as 0. A result of 10 is kept as 10 so it can be rejected below.
    let k = |weights: &[u32]| match 11 - weighted_sum(&d, weights) % 11 {
        11 => 0,
        n => n,
    };
    // The first check digit (position 10) covers the nine date and individual digits.
    let k1 = k(&[3, 7, 6, 1, 8, 9, 4, 5, 2]);
    // The second check digit (position 11) covers those nine plus the first check digit.
    let k2 = k(&[5, 4, 3, 2, 7, 6, 5, 4, 3, 2]);
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10 {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("81010750160"), Err(E::Date));
    assert_eq!(validate("11010750160"), Err(E::Checksum));
}
