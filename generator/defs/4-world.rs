// ==== al-jazair-al-raqm-al-tarifi-al-watani
// EXAMPLE: "109001601234560012"
/// Eighteen digits under Executive Decree 23-316 (2023): for a citizen, two flag digits, the
/// last three digits of the year the birth was registered, a commune code, the birth
/// certificate number, the register series and a two-digit control key. Foreigners and legal
/// persons use other layouts of the same length, and the key algorithm is not published, so
/// only the length and the digits are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    check_digits(s, &[18])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("10900160123456001"), Err(E::Length));
}

// ==== al-kuwayt-al-raqm-al-madani
// EXAMPLE: "290011501239"
/// Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as
/// YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10
/// 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The
/// Public Authority for Civil Information does not publish the weights; they are the ones
/// community validators agree on, so a checksum failure deserves a second look.
fn validate_compact(s: &str) -> Result<(), E> {
    // A Civil ID number is twelve digits.
    check_digits(s, &[12])?;
    let d = digits_of(s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if !(2..=3).contains(&d[0]) {
        return Err(E::Structure);
    }
    // Map 2 to 1900 and 3 to 2000.
    let century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if !is_calendar_date(century + field(&s[1..3]), field(&s[3..5]), field(&s[5..7])) {
        return Err(E::Date);
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    let check = 11 - weighted_sum(&d, &[2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if check < 10 && check == d[11] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("29001150123"), Err(E::Length));
    assert_eq!(validate("190011501239"), Err(E::Structure));
    assert_eq!(validate("290013501239"), Err(E::Date));
    assert_eq!(validate("290011501238"), Err(E::Checksum));
    assert_eq!(validate("290011501247"), Ok(()));
    assert_eq!(validate("000000000027"), Err(E::Structure));
}

// ==== al-urdun-al-raqm-al-watani
// EXAMPLE: "9571012345"
/// Ten digits issued by the Civil Status and Passports Department. Numbers issued before 2000
/// begin with three digits of the year of birth and a sex digit; later numbers are sequential.
/// No check digit is published, so only the length and the digits are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: ten digits. No check digit is applied because none is published.
    check_digits(s, &[10])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("957101234"), Err(E::Length));
}

// ==== angola-bilhete-de-identidade
// EXAMPLE: "000000000LA000"
/// Fourteen characters (Law 3/21, article 9): a nine-digit sequential number, two
/// alphanumeric characters (in practice the letters of the issuing province, such as LA for
/// Luanda), two version digits and a check digit. The same number is a citizen's tax number
/// (NIF). The check-digit algorithm is not published, so the shape is checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear once separators are removed.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Nine digits, two characters and three digits make fourteen.
    if s.len() != 14 {
        return Err(E::Length);
    }
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    if is_digits(&s[..9]) && is_digits(&s[11..]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("000000000LA00"), Err(E::Length));
    assert_eq!(validate("00000000ALA000"), Err(E::Structure));
    assert_eq!(validate("000000000LA00A"), Err(E::Structure));
    assert_eq!(validate("12345678901000"), Ok(()));
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
// EXAMPLE: "5VBK5VR"
/// Seven digits and upper-case letters, the personal identification number (FIN) printed on
/// the identity card. It never contains the letter O (only the digit 0), encodes nothing about
/// the holder and has no published check character.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // A FIN is exactly seven characters.
    if s.len() != 7 {
        return Err(E::Length);
    }
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    if s.contains('O') { Err(E::Structure) } else { Ok(()) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("5VBK5V"), Err(E::Length));
    assert_eq!(validate("5VBK5VO"), Err(E::Structure));
    assert_eq!(validate("5VBK5V0"), Ok(()));
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
// EXAMPLE: "1400057421"
/// Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit,
/// a six-digit serial, a check digit whose algorithm is not published, and a last digit that is
/// 1 for a legal person and 2 for a natural person.
fn validate_compact(s: &str) -> Result<(), E> {
    // A VOEN is ten digits.
    check_digits(s, &[10])?;
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if matches!(s.as_bytes()[9], b'1' | b'2') { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("140005742"), Err(E::Length));
    assert_eq!(validate("1400057423"), Err(E::Structure));
    assert_eq!(validate("1525855852"), Ok(()));
}

// ==== bharat-ayushman-bharat-health-account-number
// EXAMPLE: "12-3456-7890-1234"
/// Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA)
/// number issued by the National Health Authority. No check-digit algorithm is published, so
/// only the length and the digits are checked. Not the ABHA address (name@abdm).
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: fourteen digits. No check digit is applied because none is published.
    check_digits(s, &[14])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1234567890123"), Err(E::Length));
}

// ==== bharat-permanent-account-number
// EXAMPLE: "ABCPE1234F"
/// Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P
/// individual, C company, H Hindu undivided family, F firm, A association of persons, T trust,
/// B body of individuals, L local authority, J artificial juridical person, G government), the
/// first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose
/// algorithm is not published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // A PAN is exactly ten characters.
    if s.len() != 10 {
        return Err(E::Length);
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if !(is_upper(&s[..5]) && is_digits(&s[5..9]) && is_upper(&s[9..])) {
        return Err(E::Structure);
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    if "ABCFGHJLPT".contains(&s[3..4]) && field(&s[5..9]) != 0 { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("ABCPE1234"), Err(E::Length));
    assert_eq!(validate("ABCPE12345"), Err(E::Structure));
    assert_eq!(validate("ABCXE1234F"), Err(E::Structure));
    assert_eq!(validate("ABCPE0000F"), Err(E::Structure));
    assert_eq!(validate("ABCCE1234F"), Ok(()));
}

// ==== kenya-kra-personal-identification-number
// EXAMPLE: "A123456789Z"
/// Eleven characters: A for an individual (P for a company or other entity), nine digits and a
/// final letter, the Kenya Revenue Authority personal identification number (PIN). The final
/// letter's algorithm is not published, so the shape is checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // A KRA PIN is exactly eleven characters.
    if s.len() != 11 {
        return Err(E::Length);
    }
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    let b = s.as_bytes();
    if matches!(b[0], b'A' | b'P') && is_digits(&s[1..10]) && b[10].is_ascii_uppercase() {
        Ok(())
    } else {
        Err(E::Structure)
    }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("A12345678Z"), Err(E::Length));
    assert_eq!(validate("B123456789Z"), Err(E::Structure));
    assert_eq!(validate("A1234567890"), Err(E::Structure));
    assert_eq!(validate("P051234567Q"), Ok(()));
}

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
// EXAMPLE: "21501199010012"
/// Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a
/// registration sign, a three-digit serial and a check digit whose algorithm is not published.
/// The same number is the individual's tax number (INN); a legal entity's begins with 0.
fn validate_compact(s: &str) -> Result<(), E> {
    // A personal identification number (PIN) is fourteen digits.
    check_digits(s, &[14])?;
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if !matches!(s.as_bytes()[0], b'1' | b'2') {
        return Err(E::Structure);
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if is_calendar_date(field(&s[5..9]), field(&s[3..5]), field(&s[1..3])) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("2150119901001"), Err(E::Length));
    assert_eq!(validate("01501199010012"), Err(E::Structure));
    assert_eq!(validate("23002199010012"), Err(E::Date));
    assert_eq!(validate("12902200050011"), Ok(()));
}

// ==== libya-al-raqm-al-watani
// EXAMPLE: "119800012345"
/// Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit
/// year of birth, a six-digit serial within that year and sex, and a check digit whose
/// algorithm is not published.
fn validate_compact(s: &str) -> Result<(), E> {
    // A national number is twelve digits.
    check_digits(s, &[12])?;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if !matches!(s.as_bytes()[0], b'1' | b'2') {
        return Err(E::Structure);
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    if (1900..=2099).contains(&field(&s[1..5])) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("11980001234"), Err(E::Length));
    assert_eq!(validate("319800012345"), Err(E::Structure));
    assert_eq!(validate("118800012345"), Err(E::Structure));
    assert_eq!(validate("220050012345"), Ok(()));
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
// EXAMPLE: "123456785"
/// Nine digits, the single tax identification number (NUIT): a taxpayer-type digit, a
/// seven-digit serial and a check digit: the first eight digits times 8 9 4 5 6 7 8 9, summed,
/// modulo 11, with a remainder of 10 written as 1. The Tax Authority does not publish the
/// algorithm; it is derived from issued numbers, so a checksum failure deserves a second look.
fn validate_compact(s: &str) -> Result<(), E> {
    // A NUIT is nine digits.
    check_digits(s, &[9])?;
    let d = digits_of(s);
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    let remainder = weighted_sum(&d, &[8, 9, 4, 5, 6, 7, 8, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    let check = if remainder == 10 { 1 } else { remainder };
    if check == d[8] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("12345678"), Err(E::Length));
    assert_eq!(validate("123456784"), Err(E::Checksum));
    assert_eq!(validate("401626638"), Ok(()));
    assert_eq!(validate("100000131"), Ok(()));
    assert_eq!(validate("100000130"), Err(E::Checksum));
}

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

// ==== pilipinas-philsys-card-number
// EXAMPLE: "1234-5678-9012-3456"
/// Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the
/// front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN).
/// It encodes nothing about the holder and no check digit is published. Do not collect the PSN.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: sixteen digits. No check digit is applied because none is published.
    check_digits(s, &[16])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123456789012"), Err(E::Length));
}

// ==== qatar-al-raqm-al-shakhsi
// EXAMPLE: "28563412345"
/// Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for
/// the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit
/// serial. No check digit is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // A QID is eleven digits.
    check_digits(s, &[11])?;
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if matches!(s.as_bytes()[0], b'2' | b'3') { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("2856341234"), Err(E::Length));
    assert_eq!(validate("18563412345"), Err(E::Structure));
}

// ==== sakartvelo-piradi-nomeri
// EXAMPLE: "01001012345"
/// Eleven digits, the personal number: an administrative-unit code, a check digit, a
/// territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the
/// check-digit formula is not published, so only the length and the digits are checked.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    check_digits(s, &[11])
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0100101234"), Err(E::Length));
}

// ==== senegal-carte-d-identite-biometrique-cedeao
// EXAMPLE: "1 01 19800115 12345 6"
/// Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male,
/// 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a
/// check digit whose algorithm is not published.
fn validate_compact(s: &str) -> Result<(), E> {
    // A card number is seventeen digits.
    check_digits(s, &[17])?;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if !matches!(s.as_bytes()[0], b'1' | b'2') {
        return Err(E::Structure);
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if is_calendar_date(field(&s[3..7]), field(&s[7..9]), field(&s[9..11])) { Ok(()) } else { Err(E::Date) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("1011980011512345"), Err(E::Length));
    assert_eq!(validate("30119800115123456"), Err(E::Structure));
    assert_eq!(validate("10119800230123456"), Err(E::Date));
    assert_eq!(validate("21420000229000011"), Ok(()));
}

// ==== senegal-numero-d-identification-national
// EXAMPLE: "1 234 1985 01234"
/// Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit
/// (1 male, 2 female), the three-digit civil registry centre, the four-digit year the birth was
/// registered and a five-digit registration number, sometimes followed by a one-digit
/// differentiation index. There is no check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Thirteen digits, or fourteen with the differentiation index.
    check_digits(s, &[13, 14])?;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if matches!(s.as_bytes()[0], b'1' | b'2') { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("123419850123"), Err(E::Length));
    assert_eq!(validate("3234198501234"), Err(E::Structure));
    assert_eq!(validate("22341985012341"), Ok(()));
}

// ==== uganda-national-identification-number
// EXAMPLE: "CM90123456ABCD"
/// Fourteen characters issued by the National Identification and Registration Authority: two
/// letters (such as CM or CF, citizen male or female), eight digits beginning with the last two
/// digits of the year of birth, and four letters or digits. No check algorithm is published.
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // A NIN is exactly fourteen characters.
    if s.len() != 14 {
        return Err(E::Length);
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if is_upper(&s[..2]) && is_digits(&s[2..10]) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("CM90123456ABC"), Err(E::Length));
    assert_eq!(validate("C190123456ABCD"), Err(E::Structure));
    assert_eq!(validate("CM9012345AABCD"), Err(E::Structure));
    assert_eq!(validate("CF85012345678X"), Ok(()));
}

// ==== zambia-national-registration-card-number
// EXAMPLE: "123456/78/1"
/// Nine digits, written NNNNNN/DD/C: a six-digit serial, a two-digit district code and a
/// citizenship digit (1 Zambian, 2 Commonwealth citizen, 3 other foreigner). There is no check
/// digit. The thirteen-digit number of the new biometric card is not covered.
fn validate_compact(s: &str) -> Result<(), E> {
    // A National Registration Card number is nine digits once the slashes are removed.
    check_digits(s, &[9])?;
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    if matches!(s.as_bytes()[8], b'1'..=b'3') { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("12345678"), Err(E::Length));
    assert_eq!(validate("123456/78/4"), Err(E::Structure));
    assert_eq!(validate("479974/11/3"), Ok(()));
}

// ==== zimbabwe-national-registration-number
// EXAMPLE: "63-123456B78"
/// Eleven or twelve characters, written RR-NNNNNN(N)C-DD: a two-digit registration office
/// code, a six- or seven-digit serial, a check letter and a two-digit district code. The check
/// letter is the office code and serial read as one number, modulo 23, looked up in
/// ZABCDEFGHJKLMNPQRSTVWXY (0 is Z, 1 is A, and I, O and U are skipped). The Registrar-General
/// does not publish it; it is reconstructed from issued numbers, so a checksum failure
/// deserves a second look.
fn validate_compact(s: &str) -> Result<(), E> {
    // The check letters in order of remainder, 0 to 22.
    const LETTERS: &[u8] = b"ZABCDEFGHJKLMNPQRSTVWXY";
    // Only digits and upper-case letters may appear once separators are removed.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if !(11..=12).contains(&s.len()) {
        return Err(E::Length);
    }
    let n = s.len();
    let letter = s.as_bytes()[n - 3];
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if !(is_digits(&s[..n - 3]) && letter.is_ascii_uppercase() && is_digits(&s[n - 2..])) {
        return Err(E::Structure);
    }
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    let index = usize::try_from(modulo(&s[..n - 3], 23)).unwrap_or(0);
    if LETTERS[index] == letter { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn covers_worked_cases() {
    assert_eq!(validate("63123456B7"), Err(E::Length));
    assert_eq!(validate("63123456778"), Err(E::Structure));
    assert_eq!(validate("63-123456C78"), Err(E::Checksum));
    assert_eq!(validate("70-128273H70"), Ok(()));
    assert_eq!(validate("70-1282730L70"), Ok(()));
    assert_eq!(validate("08-123456S08"), Ok(()));
}
