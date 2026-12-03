// ==== nhs-number
// SHARED by england-national-health-service-number, cymru-rhif-y-gwasanaeth-iechyd-gwladol,
// united-kingdom-national-health-service-number, tuaisceart-eireann-health-and-care-number
// EXAMPLE: "943 476 5919"
/// Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to
/// 2. A remainder that would give check digit 10 is never issued, so it is invalid.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    check_digits(s, &[10])?;
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    let d = digits_of(s);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    let remainder = weighted_sum(&d, &[10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    let check = if remainder == 0 { 0 } else { 11 - remainder };
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if check == 10 || check != d[9] {
        return Err(E::Checksum);
    }
    // All rules passed.
    Ok(())
}
// TESTS
#[test]
fn checks_modulus11_and_unissued_ten() {
    assert_eq!(validate("9434765080"), Ok(()));
    assert_eq!(validate("9434765030"), Err(E::Checksum));
    assert_eq!(validate("9434765918"), Err(E::Checksum));
}

// ==== alba-community-health-index
// EXAMPLE: "010180 1238"
/// Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is
/// always allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine
/// with weights 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten of them (else Length).
    check_digits(s, &[10])?;
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if !is_month_day(field(&s[2..4]), field(&s[0..2])) {
        return Err(E::Date);
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    let d = digits_of(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    let remainder = weighted_sum(&d, &[10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 11 minus the remainder, with 11 written as 0.
    let check = if remainder == 0 { 0 } else { 11 - remainder };
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if check == 10 || check != d[9] {
        return Err(E::Checksum);
    }
    // Date and check digit are both valid.
    Ok(())
}
// TESTS
#[test]
fn rejects_wrong_check_and_bad_date() {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    assert_eq!(validate("0101801239"), Err(E::Checksum));
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    assert_eq!(validate("3201801238"), Err(E::Date));
    // Nine digits is one short of the required ten.
    assert_eq!(validate("010101001"), Err(E::Length));
}

// ==== belgique-numero-de-registre-national
// EXAMPLE: "85.07.30-033.28"
/// Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit
/// check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for
/// someone born in 2000 or later. The century is not written, so both are tried. A month or
/// day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis
/// number. A serial of 000 is never issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    let month = field(&s[2..4]);
    let day = field(&s[4..6]);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if month > 12 && !(20..=32).contains(&month) && !(40..=52).contains(&month) {
        return Err(E::Date);
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if day > 31 {
        return Err(E::Date);
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if field(&s[6..9]) == 0 {
        return Err(E::Structure);
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    let check = number(&s[9..]);
    let base = number(&s[..9]);
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    let expected = |n: u64| 97 - (n % 97);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if check == expected(base) || check == expected(2_000_000_000 + base) {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("20.01.01-001.37"), Ok(()));
}

#[test]
fn checks_century_bis_months_and_serial() {
    assert_eq!(validate("00.01.01-001.05"), Ok(()));
    assert_eq!(validate("85.27.30-033.71"), Ok(()));
    assert_eq!(validate("85.47.30-033.17"), Ok(()));
    assert_eq!(validate("85.00.00-001.38"), Ok(()));
    assert_eq!(validate("85.13.01-001.00"), Err(E::Date));
    assert_eq!(validate("85.07.30-000.61"), Err(E::Structure));
    assert_eq!(validate("85.07.30-033.29"), Err(E::Checksum));
}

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

// ==== polska-pesel
// EXAMPLE: "44051401359"
/// Eleven digits: YYMMDD with the month carrying the century (+80 for the 1800s, +20 for the
/// 2000s, +40 for the 2100s, +60 for the 2200s), a serial, and a check digit from weights
/// 1 3 7 9 1 3 7 9 1 3.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
    let d = digits_of(s);
    // Positions 1-2 are the year within the century.
    let yy = field(&s[0..2]);
    // Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    let month_field = field(&s[2..4]);
    // Positions 5-6 are the day.
    let dd = field(&s[4..6]);
    // Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    // 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    // encode any century, so it is a Date error.
    let century = match month_field / 20 {
        0 => 1900,
        1 => 2000,
        2 => 2100,
        3 => 2200,
        4 => 1800,
        _ => return Err(E::Date),
    };
    // With the century known, the real month is the remainder and the full date must exist
    // (leap years included); otherwise Date.
    if !is_calendar_date(century + yy, month_field % 20, dd) {
        return Err(E::Date);
    }
    // Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
    // weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
    let check = (10 - weighted_sum(&d, &[1, 3, 7, 9, 1, 3, 7, 9, 1, 3]) % 10) % 10;
    // The eleventh digit must equal it; otherwise Checksum.
    if check == d[10] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_century_offsets_and_leap_years() {
    assert_eq!(validate("99810100006"), Ok(()));
    assert_eq!(validate("00222900009"), Ok(()));
    assert_eq!(validate("00610100006"), Ok(()));
    assert_eq!(validate("00422900009"), Err(E::Date));
    assert_eq!(validate("44051401358"), Err(E::Checksum));
}

// ==== schweiz-ahv-nummer
// EXAMPLE: "756.9217.0769.85"
/// Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly thirteen (else Length).
    check_digits(s, &[13])?;
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if !s.starts_with("756") {
        return Err(E::Structure);
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    let d = digits_of(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    let sum: u32 = d[..12]
        .iter()
        .enumerate()
        .map(|(i, n)| n * if i % 2 == 0 { 1 } else { 3 })
        .sum();
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    if (10 - sum % 10) % 10 == d[12] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_country_prefix_and_ean13() {
    assert_eq!(validate("756.9217.0706.00"), Ok(()));
    assert_eq!(validate("755.9217.0769.85"), Err(E::Structure));
    assert_eq!(validate("756.9217.0769.84"), Err(E::Checksum));
}

// ==== france-numero-d-identification-au-repertoire
// COMPACT: also upper-cases nothing; Corsica's 2A and 2B must be upper case
// EXAMPLE: "2 55 08 14 168 025 38"
/// Fifteen characters: a thirteen-character body (sex, birth year and month, department,
/// commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the
/// body modulo 97, with 2A read as 19 and 2B as 18.
fn validate_compact(s: &str) -> Result<(), E> {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if s.is_empty() || !s.bytes().all(|b| b.is_ascii_digit() || b == b'A' || b == b'B') {
        return Err(E::Characters);
    }
    // Thirteen-character body plus a two-digit key.
    if s.len() != 15 {
        return Err(E::Length);
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    let department = &s[5..7];
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if !is_digits(&s[..5])
        || !(is_digits(department) || department == "2A" || department == "2B")
        || !is_digits(&s[7..])
    {
        return Err(E::Structure);
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    let body = s[..13].replace("2A", "19").replace("2B", "18");
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if u64::from(97 - modulo(&body, 97)) == number(&s[13..]) {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("A55081416802538"), Err(E::Structure));
    assert_eq!(validate("055081416802538"), Err(E::Checksum));
}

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

// ==== bulgaria-edinen-grazhdanski-nomer
// EXAMPLE: "7523169263"
/// Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a
/// three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a
/// remainder of 10 gives 0).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten (else Length).
    check_digits(s, &[10])?;
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    let d = digits_of(s);
    // Positions 1-2 are the year within the century.
    let yy = field(&s[0..2]);
    // Positions 3-4 are the month plus a century offset.
    let month_field = field(&s[2..4]);
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    let (century, month) = if month_field > 40 {
        (2000, month_field - 40)
    } else if month_field > 20 {
        (1800, month_field - 20)
    } else {
        (1900, month_field)
    };
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if !is_calendar_date(century + yy, month, field(&s[4..6])) {
        return Err(E::Date);
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    let check = weighted_sum(&d, &[2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    if check == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_century_months_and_remainder_ten() {
    assert_eq!(validate("9921010012"), Ok(()));
    assert_eq!(validate("0042290016"), Ok(()));
    assert_eq!(validate("7501010010"), Ok(()));
    assert_eq!(validate("0022290016"), Err(E::Date));
    assert_eq!(validate("7523169264"), Err(E::Checksum));
}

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

// ==== eesti-isikukood
// EXAMPLE: "37605030299"
/// Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from
/// weights 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and
/// 0 if that is 10 too).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    let d = digits_of(s);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if !(1..=8).contains(&d[0]) {
        return Err(E::Structure);
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    let century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[1..3]), field(&s[3..5]), field(&s[5..7])) {
        return Err(E::Date);
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    if baltic_check(&d) == d[10] { Ok(()) } else { Err(E::Checksum) }
}
/// The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
/// with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
/// second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
fn baltic_check(d: &[u32]) -> u32 {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    let mut check = weighted_sum(d, &[1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if check == 10 {
        check = weighted_sum(d, &[3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if check == 10 {
            check = 0;
        }
    }
    // The resulting single digit, 0 to 9.
    check
}
// TESTS
#[test]
fn checks_two_pass_modulus11_and_century() {
    assert_eq!(validate("50002290013"), Ok(()));
    assert_eq!(validate("37605030064"), Ok(()));
    assert_eq!(validate("30001010060"), Ok(()));
    assert_eq!(validate("97605030299"), Err(E::Structure));
    assert_eq!(validate("10002290013"), Err(E::Date));
    assert_eq!(validate("37605030290"), Err(E::Checksum));
}

// ==== rodne-cislo
// SHARED by cesko-rodne-cislo, slovensko-rodne-cislo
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

// ==== magyarorszag-taj-szam
// EXAMPLE: "111 111 110"
/// Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly nine (else Length).
    check_digits(s, &[9])?;
    // Digit values: d[0..8] the serial, d[8] the check digit.
    let d = digits_of(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    if weighted_sum(&d, &[3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8] {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn checks_alternating_three_seven_weights() {
    assert_eq!(validate("111 111 110"), Ok(()));
    assert_eq!(validate("123 456 788"), Ok(()));
    assert_eq!(validate("111 111 111"), Err(E::Checksum));
}

// ==== rossiya-snils
// EXAMPLE: "112-233-445 95"
/// Eleven digits, the last two a check of the first nine times 9 down to 1: the sum itself
/// under 100, 0 for 100 or 101, otherwise the sum modulo 101 (with 100 again giving 0).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    let sum = weighted_sum(&digits_of(s), &[9, 8, 7, 6, 5, 4, 3, 2, 1]);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    let check = if sum < 100 {
        sum
    } else if sum % 101 == 100 {
        0
    } else {
        sum % 101
    };
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    if u64::from(check) == number(&s[9..]) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_hundred_and_hundred_one_thresholds() {
    assert_eq!(validate("112-233-445 95"), Ok(()));
    assert_eq!(validate("22222207800"), Ok(()));
    assert_eq!(validate("22222207900"), Ok(()));
    assert_eq!(validate("99999999093"), Ok(()));
    assert_eq!(validate("22222207801"), Err(E::Checksum));
}

// ==== suomi-henkilotunnus
// COMPACT: removes spaces only, because "-" is a century sign
// EXAMPLE: "131052-308T"
/// DDMMYY, a century sign (+ for the 1800s; - and U to Y for the 1900s; A to F for the 2000s),
/// a three-digit individual number (002 to 899) and a check character: the nine digits
/// DDMMYYZZZ as a number modulo 31, looked up in 0123456789ABCDEFHJKLMNPRSTUVWXY. Letters are
/// upper case; nothing is re-cased.
fn validate_compact(s: &str) -> Result<(), E> {
    // Work on bytes so single positions can be matched directly.
    let b = s.as_bytes();
    // Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
    // sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
    // digits (individual number); position 11 a digit or upper-case check character.
    let shape = s.is_ascii()
        && b.len() == 11
        && is_digits(&s[0..6])
        && matches!(b[6], b'+' | b'-' | b'A'..=b'F' | b'U'..=b'Y')
        && is_digits(&s[7..10])
        && (b[10].is_ascii_digit() || b[10].is_ascii_uppercase());
    // A string of the right length (in characters) has a wrong character somewhere, so it is
    // reported as Characters; any other length is Length.
    if !shape {
        return Err(if s.chars().count() == 11 { E::Characters } else { E::Length });
    }
    // The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    let century = match b[6] {
        b'+' => 1800,
        b'A'..=b'F' => 2000,
        _ => 1900,
    };
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[4..6]), field(&s[2..4]), field(&s[0..2])) {
        return Err(E::Date);
    }
    // Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    // even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
    let serial = field(&s[7..10]);
    if !(2..=899).contains(&serial) {
        return Err(E::Structure);
    }
    // The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
    // sign left out.
    let n = number(&format!("{}{}", &s[0..6], &s[7..10]));
    // The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
    // are left out because they are easily confused with other characters.
    let table = b"0123456789ABCDEFHJKLMNPRSTUVWXY";
    // The remainder modulo 31 picks the character (it is always below 31, so the fallback
    // to 0 is never used).
    let index = usize::try_from(n % 31).unwrap_or(0);
    // Position 11 must be that character; otherwise Checksum.
    if table[index] == b[10] { Ok(()) } else { Err(E::Checksum) }
}
fn compact(value: &str) -> String {
    // Only spaces are removed: "-" and "+" are century signs and must stay in the value.
    value.replace(' ', "")
}
// TESTS
#[test]
fn covers_prose_example() {
    assert_eq!(validate("311280-888Y"), Ok(()));
}

#[test]
fn checks_century_signs_serial_and_leap_year() {
    assert_eq!(validate("131052+308T"), Ok(()));
    assert_eq!(validate("131052U308T"), Ok(()));
    assert_eq!(validate("290200A002C"), Ok(()));
    assert_eq!(validate("290200+002C"), Err(E::Date));
    assert_eq!(validate("131052-001B"), Err(E::Structure));
    assert_eq!(validate("131052-900T"), Err(E::Structure));
    assert_eq!(validate("131052-308A"), Err(E::Checksum));
}

// ==== italia-codice-fiscale
// COMPACT: removes spaces only
// EXAMPLE: "RSSMRA85T10A562S"
/// Sixteen upper-case characters: surname and name letters, year, a month letter
/// (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the
/// odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of
/// LMNPQRSTUV; it is read back before the date is checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    const OMOCODIA: &[u8] = b"LMNPQRSTUV";
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    const MONTHS: &[u8] = b"ABCDEHLMPRST";
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    const ODD: [u32; 26] = [
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    ];
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Always sixteen characters (else Length).
    if s.len() != 16 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    let numeric = |c: u8| c.is_ascii_digit() || OMOCODIA.contains(&c);
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    let shape = b[..6].iter().all(u8::is_ascii_uppercase)
        && numeric(b[6])
        && numeric(b[7])
        && b[8].is_ascii_uppercase()
        && numeric(b[9])
        && numeric(b[10])
        && b[11].is_ascii_uppercase()
        && b[12..15].iter().all(|&c| numeric(c))
        && b[15].is_ascii_uppercase();
    if !shape {
        return Err(E::Structure);
    }
    // Read a numeric position back as its digit, undoing any omocodia replacement. The
    // position is always below 10, so the fallback to 0 is never used.
    let digit = |c: u8| match OMOCODIA.iter().position(|&o| o == c) {
        Some(i) => u32::try_from(i).unwrap_or(0),
        None => u32::from(c - b'0'),
    };
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    let Some(month) = MONTHS.iter().position(|&m| m == b[8]) else {
        return Err(E::Date);
    };
    // Positions 10-11 are the day of birth.
    let mut day = digit(b[9]) * 10 + digit(b[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if day > 40 {
        day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if !is_month_day(u32::try_from(month).unwrap_or(0) + 1, day) {
        return Err(E::Date);
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    let sum: u32 = b[..15]
        .iter()
        .enumerate()
        .map(|(i, &c)| {
            // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
            let value = if c.is_ascii_digit() { c - b'0' } else { c - b'A' };
            if i % 2 == 0 { ODD[usize::from(value)] } else { u32::from(value) }
        })
        .sum();
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    if u32::from(b[15] - b'A') == sum % 26 { Ok(()) } else { Err(E::Checksum) }
}
fn compact(value: &str) -> String {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    value.replace(' ', "")
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("RSSMRA62B25E205I"), Ok(()));
    assert_eq!(validate("RSSMRA62B25E205Y"), Err(E::Checksum));
}

#[test]
fn checks_female_day_and_omocodia() {
    assert_eq!(validate("RSSMRA85T50A562W"), Ok(()));
    assert_eq!(validate("RSSMRA85T10A56NH"), Ok(()));
    assert_eq!(validate("RSSMRA85G10A562S"), Err(E::Date));
    assert_eq!(validate("RSSMRA85B70A562S"), Err(E::Date));
    assert_eq!(validate("RSSMRA85T101562S"), Err(E::Structure));
}

// ==== portugal-numero-de-identificacao-fiscal
// EXAMPLE: "123456789"
/// Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that
/// is 10 or 11.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly nine (else Length).
    check_digits(s, &[9])?;
    // Digit values: d[0..8] the number, d[8] the check digit.
    let d = digits_of(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    let check = 11 - weighted_sum(&d, &[9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    if (if check >= 10 { 0 } else { check }) == d[8] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_ten_and_eleven_map_to_zero() {
    assert_eq!(validate("123456789"), Ok(()));
    assert_eq!(validate("200000080"), Ok(()));
    assert_eq!(validate("200000020"), Ok(()));
    assert_eq!(validate("123456780"), Err(E::Checksum));
}

// ==== latvija-personas-kods
// EXAMPLE: "161175-19997"
/// Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An
/// older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a
/// serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the
/// first ten digits) modulo 11 modulo 10.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if s.starts_with("32") {
        return Ok(());
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    let d = digits_of(s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if d[6] > 2 {
        return Err(E::Structure);
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    let century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[4..6]), field(&s[2..4]), field(&s[0..2])) {
        return Err(E::Date);
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    let sum = i64::from(weighted_sum(&d, &[1, 6, 3, 7, 9, 10, 5, 8, 4, 2]));
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    let check = (1101 - sum).rem_euclid(11) % 10;
    // The eleventh digit must match; otherwise Checksum.
    if check == i64::from(d[10]) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_modern_prefix_and_legacy_century() {
    assert_eq!(validate("32009999999"), Ok(()));
    assert_eq!(validate("290200-20017"), Ok(()));
    assert_eq!(validate("290200-00017"), Err(E::Date));
    assert_eq!(validate("161175-39997"), Err(E::Structure));
    assert_eq!(validate("161175-19998"), Err(E::Checksum));
}

// ==== lietuva-asmens-kodas
// EXAMPLE: "33309240064"
/// Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for
/// the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same
/// two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    let d = digits_of(s);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if !(1..=6).contains(&d[0]) {
        return Err(E::Structure);
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    let century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[1..3]), field(&s[3..5]), field(&s[5..7])) {
        return Err(E::Date);
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    let mut check = weighted_sum(&d, &[1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if check == 10 {
        check = weighted_sum(&d, &[3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If that is 10 as well, the check digit is 0.
        if check == 10 {
            check = 0;
        }
    }
    // The eleventh digit must match; otherwise Checksum.
    if check == d[10] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("03309240064"), Err(E::Structure));
    assert_eq!(validate("33319240064"), Err(E::Date));
    assert_eq!(validate("13309240064"), Err(E::Checksum));
}

// ==== hrvatska-osobni-identifikacijski-broj
// EXAMPLE: "69435151530"
/// Eleven digits, the last the ISO 7064 MOD 11,10 check of the first ten.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
    // date or other meaning, so the check is the only rule.
    let d = digits_of(s);
    // ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    // 10 (with 0 replaced by 10), then double modulo 11.
    let mut a = 10;
    for n in &d[..10] {
        // Add the digit modulo 10.
        a = (a + n) % 10;
        // Use 10 instead of 0, so the doubling below never collapses to 0.
        if a == 0 {
            a = 10;
        }
        // Double modulo 11.
        a = a * 2 % 11;
    }
    // The check digit is 11 minus the final value, with 10 written as 0.
    let check = if 11 - a == 10 { 0 } else { 11 - a };
    // The eleventh digit must match; otherwise Checksum.
    if check == d[10] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_iso7064_mod_11_10() {
    assert_eq!(validate("69435151530"), Ok(()));
    assert_eq!(validate("10000000000"), Ok(()));
    assert_eq!(validate("69435151531"), Err(E::Checksum));
}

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

// ==== osterreich-sozialversicherungsnummer
// EXAMPLE: "1237 010180"
/// Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth
/// DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a
/// remainder of 10 is never issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten (else Length).
    check_digits(s, &[10])?;
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    let d = digits_of(s);
    // Serial numbers never start with 0 (Structure).
    if d[0] == 0 {
        return Err(E::Structure);
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if !is_month_day(field(&s[6..8]), field(&s[4..6])) {
        return Err(E::Date);
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    let remainder = weighted_sum(&d, &[3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    if remainder != 10 && remainder == d[3] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0237010180"), Err(E::Structure));
}

// ==== island-kennitala
// EXAMPLE: "120174-3399"
/// Ten digits: DDMMYY (a company's day has 40 added), two random digits, a check digit, and a
/// century digit (8 for the 1800s, 9 for the 1900s, 0 for the 2000s). The check is 11 minus the
/// first eight digits times 3 2 7 6 5 4 3 2 modulo 11 (11 gives 0; 10 is never issued).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten (else Length).
    check_digits(s, &[10])?;
    // Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
    let d = digits_of(s);
    // The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    // value is not used (Structure).
    let century = match d[9] {
        8 => 1800,
        9 => 1900,
        0 => 2000,
        _ => return Err(E::Structure),
    };
    // Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    let mut day = field(&s[0..2]);
    // Remove the organisation offset to get the real day.
    if day > 40 {
        day -= 40;
    }
    // Positions 5-6 year and 3-4 month; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[4..6]), field(&s[2..4]), day) {
        return Err(E::Date);
    }
    // Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
    // remainder modulo 11, with 11 written as 0.
    let check = match 11 - weighted_sum(&d, &[3, 2, 7, 6, 5, 4, 3, 2]) % 11 {
        11 => 0,
        n => n,
    };
    // A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
    if check != 10 && check == d[8] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_organisation_day_century_and_ten() {
    assert_eq!(validate("5201740019"), Ok(()));
    assert_eq!(validate("2902000080"), Ok(()));
    assert_eq!(validate("1201740709"), Err(E::Checksum));
    assert_eq!(validate("1201743391"), Err(E::Structure));
    assert_eq!(validate("2902000088"), Err(E::Date));
}

// ==== deutschland-krankenversichertennummer
// EXAMPLE: "A123456780"
/// An upper-case letter, eight digits and a check digit. The letter is read as its two-digit
/// place in the alphabet (A is 01), the ten digits are multiplied by 1 2 1 2 ..., each
/// product's digits are added, and the sum modulo 10 is the check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Always ten characters (else Length).
    if s.len() != 10 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if !b[0].is_ascii_uppercase() || !is_digits(&s[1..]) {
        return Err(E::Structure);
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    let position = u32::from(b[0] - b'A' + 1);
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    let mut digits = vec![position / 10, position % 10];
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits.extend(digits_of(&s[1..9]));
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    let sum: u32 = digits
        .iter()
        .enumerate()
        .map(|(i, n)| {
            let product = n * if i % 2 == 0 { 1 } else { 2 };
            product / 10 + product % 10
        })
        .sum();
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    if sum % 10 == u32::from(b[9] - b'0') { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0123456780"), Err(E::Structure));
}

// ==== polska-numer-identyfikacji-podatkowej
// EXAMPLE: "123-456-32-18"
/// Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten (else Length).
    check_digits(s, &[10])?;
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    let d = digits_of(s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    let remainder = weighted_sum(&d, &[6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    if remainder != 10 && remainder == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0234563218"), Err(E::Checksum));
}

// ==== united-kingdom-national-insurance-number
// EXAMPLE: "AB 12 34 56 C"
/// Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit;
/// the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the
/// prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    let first_ok = |c: u8| c.is_ascii_uppercase() && !b"DFIQUV".contains(&c);
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    let shape = first_ok(b[0])
        && first_ok(b[1])
        && b[1] != b'O'
        && is_digits(&s[2..8])
        && (b'A'..=b'D').contains(&b[8]);
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if !shape || ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"].contains(&&s[..2]) {
        return Err(E::Structure);
    }
    // There is no check digit, so the shape is all that can be verified.
    Ok(())
}
// TESTS
#[test]
fn covers_prose_example() {
    assert_eq!(validate("AB123456A"), Ok(()));
}

// ==== danmark-personnummer
// EXAMPLE: "010180-1234"
/// Ten digits: DDMMYY and four more, the first of which (the seventh digit overall) with the
/// year gives the century (0 to 3 the 1900s; 4 and 9 the 2000s up to 36, else the 1900s; 5 to 8
/// the 2000s up to 57, else the 1800s). Numbers issued since 2007 need not satisfy the old
/// Modulus-11 check, so only the date is checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten (else Length).
    check_digits(s, &[10])?;
    // Positions 5-6 are the year within the century.
    let yy = field(&s[4..6]);
    // Position 7, the first of the four serial digits, encodes the century.
    let d7 = field(&s[6..7]);
    // CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    // 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    let century = match d7 {
        0..=3 => 1900,
        4 | 9 => if yy <= 36 { 2000 } else { 1900 },
        _ => if yy <= 57 { 2000 } else { 1800 },
    };
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
    // (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    // no checksum is enforced.
    if is_calendar_date(century + yy, field(&s[2..4]), field(&s[0..2])) {
        Ok(())
    } else {
        Err(E::Date)
    }
}
// TESTS
#[test]
fn checks_seventh_digit_century_matrix() {
    assert_eq!(validate("290200-4000"), Ok(()));
    assert_eq!(validate("290200-0000"), Err(E::Date));
    assert_eq!(validate("290258-5000"), Err(E::Date));
    assert_eq!(validate("290240-9000"), Ok(()));
}

// ==== espana-codigo-de-identificacion-fiscal
// EXAMPLE: "12345678Z"
/// Eight digits and a control letter: the number modulo 23 looked up in
/// TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a
/// foreigner's NIE and a company's CIF have other shapes and are not covered.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Eight digits plus one letter: nine characters (else Length).
    if s.len() != 9 {
        return Err(E::Length);
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if !is_digits(&s[..8]) || !s.as_bytes()[8].is_ascii_uppercase() {
        return Err(E::Structure);
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    let table = b"TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    let index = usize::try_from(number(&s[..8]) % 23).unwrap_or(0);
    // Position 9 must be that letter; otherwise Checksum.
    if table[index] == s.as_bytes()[8] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("99111222J"), Ok(()));
    assert_eq!(validate("99111222M"), Err(E::Checksum));
}

// ==== nederland-burgerservice-nummer
// EXAMPLE: "111222333"
/// Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly nine (else Length).
    check_digits(s, &[9])?;
    // Signed digit values, because the last digit has a negative weight.
    let d: Vec<i64> = digits_of(s).into_iter().map(i64::from).collect();
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    let sum: i64 = d.iter().zip([9, 8, 7, 6, 5, 4, 3, 2, -1]).map(|(a, w)| a * w).sum();
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    if sum % 11 == 0 && sum != 0 { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_elfproef_and_rejects_all_zeros() {
    assert_eq!(validate("111222333"), Ok(()));
    assert_eq!(validate("000000000"), Err(E::Checksum));
    assert_eq!(validate("111222334"), Err(E::Checksum));
}

// ==== luxembourg-matricule
// EXAMPLE: "1893 1201 05732"
/// Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over
/// the first eleven digits, and a Verhoeff check digit over the same eleven digits.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly thirteen (else Length).
    check_digits(s, &[13])?;
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if !is_calendar_date(field(&s[0..4]), field(&s[4..6]), field(&s[6..8])) {
        return Err(E::Date);
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    let luhn = luhn_valid(&s[..12]);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    let verhoeff = verhoeff_valid(&format!("{}{}", &s[..11], &s[12..]));
    // Both check digits must hold; either failing is Checksum.
    if luhn && verhoeff { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn rejects_each_check_digit() {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    assert_eq!(validate("1893120105742"), Err(E::Checksum));
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    assert_eq!(validate("1893120105733"), Err(E::Checksum));
    // Month 13 does not exist, so the date rule fires before either check digit.
    assert_eq!(validate("1893130105732"), Err(E::Date));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("189312010573"), Err(E::Length));
}
