// ==== al-jazair-al-raqm-al-tarifi-al-watani
function validateCompact(s: string): ErrorKind | null {
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    return checkDigits(s, [18]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("10900160123456001")).toEqual({ valid: false, error: "Length" });
});

// ==== al-kuwayt-al-raqm-al-madani
function validateCompact(s: string): ErrorKind | null {
    // A Civil ID number is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    const d = digitsOf(s);
    const first = d[0] ?? 0;
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (first < 2 || first > 3) return "Structure";
    // Map 2 to 1900 and 3 to 2000.
    const century = 1700 + first * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!isCalendarDate(century + field(s.slice(1, 3)), field(s.slice(3, 5)), field(s.slice(5, 7)))) {
        return "Date";
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    const check = 11 - (weightedSum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11);
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return check < 10 && check === d[11] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("29001150123")).toEqual({ valid: false, error: "Length" });
    expect(validate("190011501239")).toEqual({ valid: false, error: "Structure" });
    expect(validate("290013501239")).toEqual({ valid: false, error: "Date" });
    expect(validate("290011501238")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("290011501247")).toEqual({ valid: true });
    expect(validate("000000000027")).toEqual({ valid: false, error: "Structure" });
});

// ==== al-urdun-al-raqm-al-watani
function validateCompact(s: string): ErrorKind | null {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, [10]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("957101234")).toEqual({ valid: false, error: "Length" });
});

// ==== angola-bilhete-de-identidade
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!isUpperAlnum(s)) return "Characters";
    // Nine digits, two characters and three digits make fourteen.
    if (s.length !== 14) return "Length";
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    return isDigits(s.slice(0, 9)) && isDigits(s.slice(11)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("000000000LA00")).toEqual({ valid: false, error: "Length" });
    expect(validate("00000000ALA000")).toEqual({ valid: false, error: "Structure" });
    expect(validate("000000000LA00A")).toEqual({ valid: false, error: "Structure" });
    expect(validate("12345678901000")).toEqual({ valid: true });
});

// ==== azerbaycan-ferdi-identifikasiya-nomresi
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // A FIN is exactly seven characters.
    if (s.length !== 7) return "Length";
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    return s.includes("O") ? "Structure" : null;
}
// TESTS
test("covers worked cases", () => {
    expect(validate("5VBK5V")).toEqual({ valid: false, error: "Length" });
    expect(validate("5VBK5VO")).toEqual({ valid: false, error: "Structure" });
    expect(validate("5VBK5V0")).toEqual({ valid: true });
});

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
function validateCompact(s: string): ErrorKind | null {
    // A VOEN is ten digits.
    const e = checkDigits(s, [10]);
    if (e) return e;
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    return s[9] === "1" || s[9] === "2" ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("140005742")).toEqual({ valid: false, error: "Length" });
    expect(validate("1400057423")).toEqual({ valid: false, error: "Structure" });
    expect(validate("1525855852")).toEqual({ valid: true });
});

// ==== bharat-ayushman-bharat-health-account-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, [14]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1234567890123")).toEqual({ valid: false, error: "Length" });
});

// ==== bharat-permanent-account-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // A PAN is exactly ten characters.
    if (s.length !== 10) return "Length";
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(isUpper(s.slice(0, 5)) && isDigits(s.slice(5, 9)) && isUpper(s.slice(9)))) return "Structure";
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return "ABCFGHJLPT".includes(s.slice(3, 4)) && field(s.slice(5, 9)) !== 0 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("ABCPE1234")).toEqual({ valid: false, error: "Length" });
    expect(validate("ABCPE12345")).toEqual({ valid: false, error: "Structure" });
    expect(validate("ABCXE1234F")).toEqual({ valid: false, error: "Structure" });
    expect(validate("ABCPE0000F")).toEqual({ valid: false, error: "Structure" });
    expect(validate("ABCCE1234F")).toEqual({ valid: true });
});

// ==== kenya-kra-personal-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // A KRA PIN is exactly eleven characters.
    if (s.length !== 11) return "Length";
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    return (s[0] === "A" || s[0] === "P") && isDigits(s.slice(1, 10)) && isUpper(s.slice(10))
        ? null
        : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("A12345678Z")).toEqual({ valid: false, error: "Length" });
    expect(validate("B123456789Z")).toEqual({ valid: false, error: "Structure" });
    expect(validate("A1234567890")).toEqual({ valid: false, error: "Structure" });
    expect(validate("P051234567Q")).toEqual({ valid: true });
});

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
function validateCompact(s: string): ErrorKind | null {
    // A personal identification number (PIN) is fourteen digits.
    const e = checkDigits(s, [14]);
    if (e) return e;
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!(s[0] === "1" || s[0] === "2")) return "Structure";
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return isCalendarDate(field(s.slice(5, 9)), field(s.slice(3, 5)), field(s.slice(1, 3))) ? null : "Date";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("2150119901001")).toEqual({ valid: false, error: "Length" });
    expect(validate("01501199010012")).toEqual({ valid: false, error: "Structure" });
    expect(validate("23002199010012")).toEqual({ valid: false, error: "Date" });
    expect(validate("12902200050011")).toEqual({ valid: true });
});

// ==== libya-al-raqm-al-watani
function validateCompact(s: string): ErrorKind | null {
    // A national number is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] === "1" || s[0] === "2")) return "Structure";
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    const year = field(s.slice(1, 5));
    return year >= 1900 && year <= 2099 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("11980001234")).toEqual({ valid: false, error: "Length" });
    expect(validate("319800012345")).toEqual({ valid: false, error: "Structure" });
    expect(validate("118800012345")).toEqual({ valid: false, error: "Structure" });
    expect(validate("220050012345")).toEqual({ valid: true });
});

// ==== mocambique-numero-unico-de-identificacao-tributaria
function validateCompact(s: string): ErrorKind | null {
    // A NUIT is nine digits.
    const e = checkDigits(s, [9]);
    if (e) return e;
    const d = digitsOf(s);
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    const remainder = weightedSum(d, [8, 9, 4, 5, 6, 7, 8, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    const check = remainder === 10 ? 1 : remainder;
    return check === d[8] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("12345678")).toEqual({ valid: false, error: "Length" });
    expect(validate("123456784")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("401626638")).toEqual({ valid: true });
    expect(validate("100000131")).toEqual({ valid: true });
    expect(validate("100000130")).toEqual({ valid: false, error: "Checksum" });
});

// ==== mongol-registriin-dugaar
function validateCompact(s: string): ErrorKind | null {
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    const LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    // One code point is a letter when it is one of the 35 (all single UTF-16 code units).
    const letter = (c: string): boolean => c.length === 1 && LETTERS.includes(c);
    // One code point is an ASCII digit.
    const digit = (c: string): boolean => c.length === 1 && c >= "0" && c <= "9";
    // Split into code points, as Rust's chars do.
    const chars = [...s];
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if (chars.length === 0 || !chars.every((c) => digit(c) || letter(c))) return "Characters";
    // Two letters and eight digits: ten characters (not UTF-16 units), else Length.
    if (chars.length !== 10) return "Length";
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if (!(letter(chars[0] ?? "") && letter(chars[1] ?? "") && chars.slice(2).every(digit))) return "Structure";
    // The eight digits, now ASCII, so string positions are character positions.
    const d = chars.slice(2).join("");
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    let month = field(d.slice(2, 4));
    let year = 1900 + field(d.slice(0, 2));
    if (month > 20) {
        year = 2000 + field(d.slice(0, 2));
        month -= 20;
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    return isCalendarDate(year, month, field(d.slice(4, 6))) ? null : "Date";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("УБ9001011")).toEqual({ valid: false, error: "Length" });
    expect(validate("У190010112")).toEqual({ valid: false, error: "Structure" });
    expect(validate("УБ90130112")).toEqual({ valid: false, error: "Date" });
    expect(validate("ӨҮ02270934")).toEqual({ valid: true });
    expect(validate("уб90010112")).toEqual({ valid: false, error: "Characters" });
    expect(validate("UB90010112")).toEqual({ valid: false, error: "Characters" });
});

// ==== pilipinas-philsys-card-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, [16]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456789012")).toEqual({ valid: false, error: "Length" });
});

// ==== qatar-al-raqm-al-shakhsi
function validateCompact(s: string): ErrorKind | null {
    // A QID is eleven digits.
    const e = checkDigits(s, [11]);
    if (e) return e;
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    return s[0] === "2" || s[0] === "3" ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("2856341234")).toEqual({ valid: false, error: "Length" });
    expect(validate("18563412345")).toEqual({ valid: false, error: "Structure" });
});

// ==== sakartvelo-piradi-nomeri
function validateCompact(s: string): ErrorKind | null {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return checkDigits(s, [11]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0100101234")).toEqual({ valid: false, error: "Length" });
});

// ==== senegal-carte-d-identite-biometrique-cedeao
function validateCompact(s: string): ErrorKind | null {
    // A card number is seventeen digits.
    const e = checkDigits(s, [17]);
    if (e) return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] === "1" || s[0] === "2")) return "Structure";
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    return isCalendarDate(field(s.slice(3, 7)), field(s.slice(7, 9)), field(s.slice(9, 11))) ? null : "Date";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1011980011512345")).toEqual({ valid: false, error: "Length" });
    expect(validate("30119800115123456")).toEqual({ valid: false, error: "Structure" });
    expect(validate("10119800230123456")).toEqual({ valid: false, error: "Date" });
    expect(validate("21420000229000011")).toEqual({ valid: true });
});

// ==== senegal-numero-d-identification-national
function validateCompact(s: string): ErrorKind | null {
    // Thirteen digits, or fourteen with the differentiation index.
    const e = checkDigits(s, [13, 14]);
    if (e) return e;
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return s[0] === "1" || s[0] === "2" ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123419850123")).toEqual({ valid: false, error: "Length" });
    expect(validate("3234198501234")).toEqual({ valid: false, error: "Structure" });
    expect(validate("22341985012341")).toEqual({ valid: true });
});

// ==== uganda-national-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // A NIN is exactly fourteen characters.
    if (s.length !== 14) return "Length";
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    return isUpper(s.slice(0, 2)) && isDigits(s.slice(2, 10)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("CM90123456ABC")).toEqual({ valid: false, error: "Length" });
    expect(validate("C190123456ABCD")).toEqual({ valid: false, error: "Structure" });
    expect(validate("CM9012345AABCD")).toEqual({ valid: false, error: "Structure" });
    expect(validate("CF85012345678X")).toEqual({ valid: true });
});

// ==== zambia-national-registration-card-number
function validateCompact(s: string): ErrorKind | null {
    // A National Registration Card number is nine digits once the slashes are removed.
    const e = checkDigits(s, [9]);
    if (e) return e;
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    const last = s[8] ?? "";
    return last >= "1" && last <= "3" ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("12345678")).toEqual({ valid: false, error: "Length" });
    expect(validate("123456/78/4")).toEqual({ valid: false, error: "Structure" });
    expect(validate("479974/11/3")).toEqual({ valid: true });
});

// ==== zimbabwe-national-registration-number
function validateCompact(s: string): ErrorKind | null {
    // The check letters in order of remainder, 0 to 22.
    const LETTERS = "ZABCDEFGHJKLMNPQRSTVWXY";
    // Only digits and upper-case letters may appear once separators are removed.
    if (!isUpperAlnum(s)) return "Characters";
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if (s.length < 11 || s.length > 12) return "Length";
    const n = s.length;
    const letter = s.slice(n - 3, n - 2);
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if (!(isDigits(s.slice(0, n - 3)) && isUpper(letter) && isDigits(s.slice(n - 2)))) return "Structure";
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    return LETTERS[modulo(s.slice(0, n - 3), 23)] === letter ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("63123456B7")).toEqual({ valid: false, error: "Length" });
    expect(validate("63123456778")).toEqual({ valid: false, error: "Structure" });
    expect(validate("63-123456C78")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("70-128273H70")).toEqual({ valid: true });
    expect(validate("70-1282730L70")).toEqual({ valid: true });
    expect(validate("08-123456S08")).toEqual({ valid: true });
});
