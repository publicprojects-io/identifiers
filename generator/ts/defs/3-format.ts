// ==== aotearoa-national-health-index
function validateCompact(s: string): ErrorKind | null {
    // The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
    // A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
    const LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZ";
    // Anything other than digits and upper-case letters is a Characters error.
    if (!isUpperAlnum(s)) return "Characters";
    // Both formats are exactly seven characters long; anything else is a Length error.
    if (s.length !== 7) return "Length";
    // True when the character is one of the 24 NHI letters (so I and O are rejected).
    const letter = (c: string): boolean => c.length === 1 && LETTERS.includes(c);
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if (!([...s.slice(0, 3)].every(letter) && isDigits(s.slice(3, 5)))) return "Structure";
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if (letter(s[5] ?? "") && letter(s[6] ?? "")) return null;
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if (!isDigits(s.slice(5, 7))) return "Structure";
    // Value of one character: a letter is its 1-based position in LETTERS, a digit its face
    // value. Only letters and digits can reach here, so the digit branch only sees digits.
    const value = (c: string): number => {
        const i = LETTERS.indexOf(c);
        return i >= 0 ? i + 1 : c.charCodeAt(0) - 48;
    };
    // Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    const values = [...s.slice(0, 6)].map(value);
    const remainder = weightedSum(values, [7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if (remainder === 0) return "Checksum";
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    return (11 - remainder) % 10 === s.charCodeAt(6) - 48 ? null : "Checksum";
}
// TESTS
test("checks the original format", () => {
    // A valid original-format number whose check digit matches.
    expect(validate("ZZZ0024")).toEqual({ valid: true });
    // Another valid number with ordinary letters, from the published test range.
    expect(validate("ABC1235")).toEqual({ valid: true });
    // The same payload as a valid number with a wrong final digit fails the check.
    expect(validate("ZZZ0017")).toEqual({ valid: false, error: "Checksum" });
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    expect(validate("ZZI0016")).toEqual({ valid: false, error: "Structure" });
    // Lower-case letters are not accepted.
    expect(validate("zzz0016")).toEqual({ valid: false, error: "Characters" });
});
test("accepts the new format shape", () => {
    // AAANNAX: the new format is accepted on shape alone.
    expect(validate("ABC12DV")).toEqual({ valid: true });
    // A letter then a digit at the end fits neither format.
    expect(validate("ABC12D1")).toEqual({ valid: false, error: "Structure" });
    // The letter O is excluded from the alphabet in the new format too.
    expect(validate("ABC12OV")).toEqual({ valid: false, error: "Structure" });
});

test("covers worked cases", () => {
    expect(validate("ZZZ001")).toEqual({ valid: false, error: "Length" });
});

// ==== brasil-cartao-nacional-de-saude
function validateCompact(s: string): ErrorKind | null {
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    const e = checkDigits(s, [15]);
    if (e) return e;
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    if (!["1", "2", "7", "8", "9"].includes(s[0] ?? "")) return "Structure";
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    const weights = [15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1];
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    return weightedSum(digitsOf(s), weights) % 11 === 0 ? null : "Checksum";
}
// TESTS
test("checks the weighted sum", () => {
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    expect(validate("700000000000006")).toEqual({ valid: false, error: "Checksum" });
    // A leading 3 is not a card type that is issued.
    expect(validate("300000000000005")).toEqual({ valid: false, error: "Structure" });
});

test("covers worked cases", () => {
    expect(validate("70000000000000")).toEqual({ valid: false, error: "Length" });
});

// ==== cesko-cestovni-pas
function validateCompact(s: string): ErrorKind | null {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return checkDigits(s, [8, 9]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1234567")).toEqual({ valid: false, error: "Length" });
});

// ==== kypros-national-passport-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!isUpperAlnum(s)) return "Characters";
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    let ok: boolean;
    switch (s[0]) {
        case "E":
            ok = s.length === 7;
            break;
        case "K":
            ok = s.length === 9;
            break;
        default:
            return "Structure";
    }
    // A known series letter with the other series' length (or any other length) is Length.
    if (!ok) return "Length";
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    return isDigits(s.slice(1)) ? null : "Structure";
}
// TESTS
test("accepts both generations", () => {
    // An older E-series passport number of seven characters.
    expect(validate("E123456")).toEqual({ valid: true });
    // An E-series number with the K-series length is rejected on length.
    expect(validate("E12345678")).toEqual({ valid: false, error: "Length" });
    // X is not a passport series letter.
    expect(validate("X1234567")).toEqual({ valid: false, error: "Structure" });
});

// ==== ellada-dematerialised-securities-system
function validateCompact(s: string): ErrorKind | null {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, [10]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456789")).toEqual({ valid: false, error: "Length" });
});

// ==== espana-tarjeta-sanitaria-individual
function validateCompact(s: string): ErrorKind | null {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!isUpperAlnum(s)) return "Characters";
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return s.length >= 8 && s.length <= 16 ? null : "Length";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("00000000000000000000")).toEqual({ valid: false, error: "Length" });
});

// ==== eire-individual-health-identifier
function validateCompact(s: string): ErrorKind | null {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return checkDigits(s, [10]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456789")).toEqual({ valid: false, error: "Length" });
});

// ==== liechtenstein-national-identity-card-number
function validateCompact(s: string): ErrorKind | null {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    return lettersThenDigits(s, 2, 8) === null ? null : lettersThenDigits(s, 2, 9);
}
/**
 * Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
 * a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
 * `Length`, and letters and digits in the wrong places are `Structure`.
 */
function lettersThenDigits(s: string, letters: number, digits: number): ErrorKind | null {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return "Characters";
    // The total length is fixed by the layout.
    if (s.length !== letters + digits) return "Length";
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.slice(0, letters)) && isDigits(s.slice(letters)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("ID0221435860")).toEqual({ valid: false, error: "Length" });
    expect(validate("0D022143586")).toEqual({ valid: false, error: "Structure" });
});

// ==== liechtenstein-passport-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 1, 5);
}
/**
 * Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
 * a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
 * `Length`, and letters and digits in the wrong places are `Structure`.
 */
function lettersThenDigits(s: string, letters: number, digits: number): ErrorKind | null {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return "Characters";
    // The total length is fixed by the layout.
    if (s.length !== letters + digits) return "Length";
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.slice(0, letters)) && isDigits(s.slice(letters)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("R0053")).toEqual({ valid: false, error: "Length" });
    expect(validate("000536")).toEqual({ valid: false, error: "Structure" });
});

// ==== portugal-passaporte
function validateCompact(s: string): ErrorKind | null {
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 1, 6);
}
/**
 * Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
 * a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
 * `Length`, and letters and digits in the wrong places are `Structure`.
 */
function lettersThenDigits(s: string, letters: number, digits: number): ErrorKind | null {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return "Characters";
    // The total length is fixed by the layout.
    if (s.length !== letters + digits) return "Length";
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.slice(0, letters)) && isDigits(s.slice(letters)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("C12345")).toEqual({ valid: false, error: "Length" });
    expect(validate("0123456")).toEqual({ valid: false, error: "Structure" });
});

// ==== romania-pasaport
function validateCompact(s: string): ErrorKind | null {
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 2, 6);
}
/**
 * Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
 * a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
 * `Length`, and letters and digits in the wrong places are `Structure`.
 */
function lettersThenDigits(s: string, letters: number, digits: number): ErrorKind | null {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return "Characters";
    // The total length is fixed by the layout.
    if (s.length !== letters + digits) return "Length";
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.slice(0, letters)) && isDigits(s.slice(letters)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("AB12345")).toEqual({ valid: false, error: "Length" });
    expect(validate("0B123456")).toEqual({ valid: false, error: "Structure" });
});

// ==== slovensko-pas
function validateCompact(s: string): ErrorKind | null {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 2, 7);
}
/**
 * Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
 * a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
 * `Length`, and letters and digits in the wrong places are `Structure`.
 */
function lettersThenDigits(s: string, letters: number, digits: number): ErrorKind | null {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) return "Characters";
    // The total length is fixed by the layout.
    if (s.length !== letters + digits) return "Length";
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.slice(0, letters)) && isDigits(s.slice(letters)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("AB123456")).toEqual({ valid: false, error: "Length" });
    expect(validate("0B1234567")).toEqual({ valid: false, error: "Structure" });
});

// ==== lietuva-pasas
function validateCompact(s: string): ErrorKind | null {
    // Format only: eight digits. No check digit is applied because none is published.
    return checkDigits(s, [8]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1234567")).toEqual({ valid: false, error: "Length" });
});

// ==== malta-national-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!isUpperAlnum(s)) return "Characters";
    // Seven digits plus one suffix letter make eight characters.
    if (s.length !== 8) return "Length";
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    const suffix = s[7] ?? "";
    return isDigits(s.slice(0, 7)) && suffix.length === 1 && "ABGHLMPZ".includes(suffix) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0123456")).toEqual({ valid: false, error: "Length" });
    expect(validate("A123456M")).toEqual({ valid: false, error: "Structure" });
});

// ==== malta-passport-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: seven digits. No check digit is applied because none is published.
    return checkDigits(s, [7]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456")).toEqual({ valid: false, error: "Length" });
});

// ==== nederland-paspoort-nummer
function validateCompact(s: string): ErrorKind | null {
    // Dutch passports and identity cards share one document-number layout.
    return dutchDocumentNumber(s);
}
/**
 * Checks the Dutch travel-document number layout: nine digits or upper-case letters
 * (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
 * (else `Structure`). No check digit is published, so none is applied.
 */
function dutchDocumentNumber(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // The document number is always nine characters.
    if (s.length !== 9) return "Length";
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    const shape = isUpper(s.slice(0, 2)) && isDigits(s.slice(8, 9)) && !s.includes("O");
    // Any deviation from that layout is a Structure error.
    return shape ? null : "Structure";
}
// TESTS
test("rejects the letter o", () => {
    // The letter O is never used in a document number.
    expect(validate("SPOCI2014")).toEqual({ valid: false, error: "Structure" });
    // The second character must be a letter, not a digit.
    expect(validate("S1ECI2014")).toEqual({ valid: false, error: "Structure" });
    // The last character must be a digit.
    expect(validate("SPECI201X")).toEqual({ valid: false, error: "Structure" });
});

test("covers worked cases", () => {
    expect(validate("SPECI201")).toEqual({ valid: false, error: "Length" });
});

// ==== nederland-identiteitskaart-nummer
function validateCompact(s: string): ErrorKind | null {
    // Identity cards use the same document-number layout as Dutch passports.
    return dutchDocumentNumber(s);
}
/**
 * Checks the Dutch travel-document number layout: nine digits or upper-case letters
 * (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
 * (else `Structure`). No check digit is published, so none is applied.
 */
function dutchDocumentNumber(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // The document number is always nine characters.
    if (s.length !== 9) return "Length";
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    const shape = isUpper(s.slice(0, 2)) && isDigits(s.slice(8, 9)) && !s.includes("O");
    // Any deviation from that layout is a Structure error.
    return shape ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("IZR12345")).toEqual({ valid: false, error: "Length" });
    expect(validate("0ZR123456")).toEqual({ valid: false, error: "Structure" });
});

// ==== pilipinas-philhealth-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return checkDigits(s, [12]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("12345678901")).toEqual({ valid: false, error: "Length" });
});

// ==== hanguk-jumin-deungnok-beonho
function validateCompact(s: string): ErrorKind | null {
    // Digits only (else Characters), thirteen of them (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    let century: number;
    switch (s[6]) {
        case "9":
        case "0":
            century = 1800;
            break;
        case "1":
        case "2":
        case "5":
        case "6":
            century = 1900;
            break;
        default:
            century = 2000;
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    return isCalendarDate(century + field(s.slice(0, 2)), field(s.slice(2, 4)), field(s.slice(4, 6))) ? null : "Date";
}
// TESTS
test("uses the century digit", () => {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect(validate("000229-3000000")).toEqual({ valid: true });
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect(validate("000229-1000000")).toEqual({ valid: false, error: "Date" });
});

test("covers worked cases", () => {
    expect(validate("800101123456")).toEqual({ valid: false, error: "Length" });
});

// ==== misr-al-raqm-al-qawmi
function validateCompact(s: string): ErrorKind | null {
    // Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    // Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    // governorates, and 88 for people born abroad.
    const GOVERNORATES = [
        1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
        33, 34, 35, 88,
    ];
    // Digits only (else Characters), fourteen of them (else Length).
    const e = checkDigits(s, [14]);
    if (e) return e;
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    let century: number;
    switch (s[0]) {
        case "2":
            century = 1900;
            break;
        case "3":
            century = 2000;
            break;
        default:
            return "Structure";
    }
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if (!isCalendarDate(century + field(s.slice(1, 3)), field(s.slice(3, 5)), field(s.slice(5, 7)))) return "Date";
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    return GOVERNORATES.includes(field(s.slice(7, 9))) ? null : "Structure";
}
// TESTS
test("checks century date and governorate", () => {
    // Century digit 1 is not issued.
    expect(validate("19001011234567")).toEqual({ valid: false, error: "Structure" });
    // 30 February 1990 is not a real date.
    expect(validate("29002301234567")).toEqual({ valid: false, error: "Date" });
    // Governorate 99 does not exist.
    expect(validate("29001019934567")).toEqual({ valid: false, error: "Structure" });
});

test("covers worked cases", () => {
    expect(validate("2900101123456")).toEqual({ valid: false, error: "Length" });
});

// ==== viet-nam-can-cuoc-cong-dan
function validateCompact(s: string): ErrorKind | null {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, [12]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("00108012345")).toEqual({ valid: false, error: "Length" });
});

// ==== pakistan-computerized-national-identity-card
function validateCompact(s: string): ErrorKind | null {
    // Digits only (else Characters), thirteen of them (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    const first = s.charCodeAt(0);
    return first >= 49 && first <= 55 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("352021234567")).toEqual({ valid: false, error: "Length" });
    expect(validate("0520212345671")).toEqual({ valid: false, error: "Structure" });
});

// ==== colombia-cedula-de-ciudadania
function validateCompact(s: string): ErrorKind | null {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return checkDigits(s, [6, 7, 8, 9, 10]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("10203040500")).toEqual({ valid: false, error: "Length" });
});

// ==== nigeria-national-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: eleven digits. No check digit is applied because none is published.
    return checkDigits(s, [11]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("1234567890")).toEqual({ valid: false, error: "Length" });
});

// ==== peru-documento-nacional-de-identidad
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!isUpperAlnum(s)) return "Characters";
    // Eight digits alone, or eight digits plus the check character.
    if (s.length !== 8 && s.length !== 9) return "Length";
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!isDigits(s.slice(0, 8))) return "Characters";
    // Without the optional check character there is nothing more to verify.
    if (s.length === 8) return null;
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    const r = weightedSum(digitsOf(s.slice(0, 8)), [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    const check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    return "65432110987"[r] === check || "KJIHGFEDCBA"[r] === check ? null : "Checksum";
}
// TESTS
test("accepts with or without the check character", () => {
    // The bare eight-digit number has no check to fail.
    expect(validate("10117410")).toEqual({ valid: true });
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect(validate("10117410-G")).toEqual({ valid: true });
    // A wrong check digit is rejected.
    expect(validate("10117410-3")).toEqual({ valid: false, error: "Checksum" });
});

test("covers worked cases", () => {
    expect(validate("1011741020")).toEqual({ valid: false, error: "Length" });
});

// ==== republica-dominicana-cedula-de-identidad-y-electoral
function validateCompact(s: string): ErrorKind | null {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return checkDigits(s, [11]);
}
/**
 * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
 * not a rejection: a few early numbers fail it and are still valid.
 *
 * @example
 * ```ts
 * luhnCheckPasses("001-1391820-5"); // true
 * ```
 */
export function luhnCheckPasses(value: string): boolean {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return luhnValid(compactUnchecked(requireString(value, "luhnCheckPasses")));
}
// TESTS
test("luhn is advisory", () => {
    // A number failing Luhn is still accepted by validate.
    expect(validate("001-1391820-4")).toEqual({ valid: true });
    // The advisory check reports the Luhn failure.
    expect(luhnCheckPasses("001-1391820-4")).toBe(false);
    expect(luhnCheckPasses("001-1391820-5")).toBe(true);
    expect(luhnCheckPasses("")).toBe(false);
    expect(() => luhnCheckPasses(null as unknown as string)).toThrow(/^luhnCheckPasses:/);
});

test("covers worked cases", () => {
    expect(validate("0011391820")).toEqual({ valid: false, error: "Length" });
});

// ==== costa-rica-cedula-de-identidad
function validateCompact(s: string): ErrorKind | null {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    const e = checkDigits(s, [9, 10]);
    if (e) return e;
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    let t = s;
    if (t.length === 10) {
        if (!t.startsWith("0")) return "Structure";
        t = t.slice(1);
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    return t.startsWith("0") ? "Structure" : null;
}
function compact(value: string): string {
    // Trim white space as Rust's str::trim does (the Unicode White_Space set). This differs
    // from String.prototype.trim: Rust also trims U+0085 and does not trim U+FEFF.
    const trimmed = value.replace(
        /^[\t\n\v\f\r \u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000]+|[\t\n\v\f\r \u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000]+$/g,
        "",
    );
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    const parts = trimmed.split("-");
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    const [province, volume, entry] = parts;
    if (
        parts.length === 3 &&
        province !== undefined &&
        volume !== undefined &&
        entry !== undefined &&
        parts.every((p) => isDigits(p)) &&
        province.length === 1 &&
        volume.length <= 4 &&
        entry.length <= 4
    ) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return province + volume.padStart(4, "0") + entry.padStart(4, "0");
    }
    // Any other written form: just remove separators and let validateCompact judge it.
    return stripSeparators(value);
}
// TESTS
test("reads the dashed form", () => {
    // The dashed form with short parts is zero-padded to nine digits.
    expect(compact("1-613-584")).toBe("106130584");
    // That padded form is then accepted.
    expect(validate("1-613-584")).toEqual({ valid: true });
    // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    expect(compact("\u00a01-613-584\u3000")).toBe("106130584");
    expect(validate("\u00a01-613-584\u3000")).toEqual({ valid: true });
    expect(validate("\u001c1-613-584")).toEqual({ valid: false, error: "Characters" });
    // The ten-digit form with a leading zero is accepted.
    expect(validate("0106130584")).toEqual({ valid: true });
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect(validate("0006130584")).toEqual({ valid: false, error: "Structure" });
});

test("covers worked cases", () => {
    expect(validate("10613058")).toEqual({ valid: false, error: "Length" });
});

// ==== guatemala-codigo-unico-de-identificacion
function validateCompact(s: string): ErrorKind | null {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    const MUNICIPALITIES = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    const department = field(s.slice(9, 11));
    const municipality = field(s.slice(11, 13));
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    const count = department >= 1 ? MUNICIPALITIES[department - 1] : undefined;
    if (count === undefined) return "Structure";
    // The municipality must be 01 up to that department's count, else Structure.
    return municipality >= 1 && municipality <= count ? null : "Structure";
}
// TESTS
test("checks department and municipality", () => {
    // Department 23 does not exist.
    expect(validate("2643138602301")).toEqual({ valid: false, error: "Structure" });
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect(validate("2643138600118")).toEqual({ valid: false, error: "Structure" });
    // Municipality 17, the last one in department 01, is accepted.
    expect(validate("2643138600117")).toEqual({ valid: true });
});

test("covers worked cases", () => {
    expect(validate("264313860010")).toEqual({ valid: false, error: "Length" });
});

// ==== mauritius-national-identity-card-number
function validateCompact(s: string): ErrorKind | null {
    // The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
    // Only the first 17 entries (0-9, A-G) can appear as a check character.
    const ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) return "Characters";
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if (s.length !== 14) return "Length";
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    if (!isUpper(s.slice(0, 1)) || !isDigits(s.slice(1, 13))) return "Structure";
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if (!isMonthDay(field(s.slice(3, 5)), field(s.slice(1, 3)))) return "Date";
    // Value of a character: its index in ALPHABET (always found, since s is upper alnum).
    const value = (c: string): number => Math.max(ALPHABET.indexOf(c), 0);
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    let sum = 0;
    for (let i = 0; i < 13; i++) sum += value(s[i] ?? "") * (14 - i);
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    const index = (17 - (sum % 17)) % 17;
    // The last character (position 13) must be ALPHABET[index], else a Checksum error.
    return ALPHABET[index] === s[13] ? null : "Checksum";
}
// TESTS
test("checks date and check character", () => {
    // A wrong check character is rejected.
    expect(validate("J0101801234566")).toEqual({ valid: false, error: "Checksum" });
    // Day 32 is not a real day of the month.
    expect(validate("J3201801234565")).toEqual({ valid: false, error: "Date" });
});

test("covers worked cases", () => {
    expect(validate("J010180123456")).toEqual({ valid: false, error: "Length" });
    expect(validate("00101801234565")).toEqual({ valid: false, error: "Structure" });
});

// ==== ghana-card-personal-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if (!isUpperAlnum(s)) return "Characters";
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if (!(s.length >= 12 && s.length <= 14)) return "Length";
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    return isUpper(s.slice(0, 3)) && isDigits(s.slice(3, s.length - 1)) ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("00000000000000000000")).toEqual({ valid: false, error: "Length" });
    expect(validate("0HA1234567891")).toEqual({ valid: false, error: "Structure" });
});

// ==== ityopya-fayda-identification-number
function validateCompact(s: string): ErrorKind | null {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, [12]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("12345678901")).toEqual({ valid: false, error: "Length" });
});

// ==== bangladesh-national-identity-card
function validateCompact(s: string): ErrorKind | null {
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    return checkDigits(s, [10, 13, 17]);
}
// TESTS
test("covers worked cases", () => {
    expect(validate("123456789")).toEqual({ valid: false, error: "Length" });
});

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
function validateCompact(s: string): ErrorKind | null {
    // Digits only (else Characters), fourteen of them (else Length).
    const e = checkDigits(s, [14]);
    if (e) return e;
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    const first = s.charCodeAt(0);
    return first >= 49 && first <= 54 ? null : "Structure";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("3123456789012")).toEqual({ valid: false, error: "Length" });
    expect(validate("01234567890123")).toEqual({ valid: false, error: "Structure" });
});

// ==== sri-lanka-national-identity-card
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if (!isUpperAlnum(s)) return "Characters";
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    let day: number;
    if (s.length === 10 && isDigits(s.slice(0, 9)) && (s[9] === "V" || s[9] === "X")) {
        day = field(s.slice(2, 5));
    } else if (s.length === 12 && isDigits(s)) {
        day = field(s.slice(4, 7));
    } else if (s.length === 10 || s.length === 12) {
        return "Structure";
    } else {
        return "Length";
    }
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    return (day >= 1 && day <= 366) || (day >= 501 && day <= 866) ? null : "Date";
}
// TESTS
test("accepts both forms", () => {
    // The twelve-digit form issued since 2016.
    expect(validate("197419202757")).toEqual({ valid: true });
    // Day 399 falls between the male and female ranges.
    expect(validate("743992757V")).toEqual({ valid: false, error: "Date" });
    // The old form must end in V or X.
    expect(validate("742192757Q")).toEqual({ valid: false, error: "Structure" });
});

test("covers worked cases", () => {
    expect(validate("742192757")).toEqual({ valid: false, error: "Length" });
});
