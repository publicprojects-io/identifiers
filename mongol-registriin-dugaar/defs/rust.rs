// ==== mongol-registriin-dugaar
// EXAMPLE: "УБ90010112"
/// Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits:
/// the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex
/// digit (odd male, even female) and a control digit whose algorithm is not published.
fn validate_compact(s: &str) -> Result<(), E> {
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    const LETTERS: &str = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    let letter = |c: char| LETTERS.contains(c);
    let chars: Vec<char> = s.chars().collect();
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if chars.is_empty() || !chars.iter().all(|&c| c.is_ascii_digit() || letter(c)) {
        return Err(E::Characters);
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if chars.len() != 10 {
        return Err(E::Length);
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if !(letter(chars[0]) && letter(chars[1]) && chars[2..].iter().all(char::is_ascii_digit)) {
        return Err(E::Structure);
    }
    // The eight digits, now ASCII, so byte positions are character positions.
    let d: String = chars[2..].iter().collect();
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    let month = field(&d[2..4]);
    let (year, month) = if month > 20 { (2000 + field(&d[..2]), month - 20) } else { (1900 + field(&d[..2]), month) };
    // The birth date must be a real day, else Date. The control digit is not checked.
    if is_calendar_date(year, month, field(&d[4..6])) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("УБ9001011"), Err(E::Length));
    assert_eq!(validate("У190010112"), Err(E::Structure));
    assert_eq!(validate("УБ90130112"), Err(E::Date));
    assert_eq!(validate("ӨҮ02270934"), Ok(()));
    assert_eq!(validate("уб90010112"), Err(E::Characters));
    assert_eq!(validate("UB90010112"), Err(E::Characters));
}
