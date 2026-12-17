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
