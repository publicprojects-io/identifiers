// ==== canada-social-insurance-number
function validateCompact(s: string): ErrorKind | null {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    const e = checkDigits(s, [9]);
    if (e) return e;
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return luhnValid(s) ? null : "Checksum";
}
// TESTS
test("checks luhn digit", () => {
    expect(validate("046 454 286")).toEqual({ valid: true });
    expect(validate("046 454 287")).toEqual({ valid: false, error: "Checksum" });
});

// ==== australia-tax-file-number
function validateCompact(s: string): ErrorKind | null {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    return weightedSum(digitsOf(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 === 0 ? null : "Checksum";
}
// TESTS
test("checks nine digit weights", () => {
    expect(validate("123 456 782")).toEqual({ valid: true });
    expect(validate("123 456 78")).toEqual({ valid: false, error: "Length" });
    expect(validate("123 456 783")).toEqual({ valid: false, error: "Checksum" });
});

// ==== bharat-aadhaar
function validateCompact(s: string): ErrorKind | null {
    // An Aadhaar number is always twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s.startsWith("0") || s.startsWith("1")) return "Structure";
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeffValid(s) ? null : "Checksum";
}
// TESTS
test("rejects a leading one and a wrong check", () => {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect(validate("1341 2341 2346")).toEqual({ valid: false, error: "Structure" });
    // The example number with its last digit changed fails the Verhoeff check.
    expect(validate("2341 2341 2345")).toEqual({ valid: false, error: "Checksum" });
});

// ==== chile-rol-unico-nacional
function validateCompact(s: string): ErrorKind | null {
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    const last = s.slice(-1);
    const shape = s.length > 0 && /^[0-9]*$/.test(s.slice(0, -1)) && /^[0-9K]$/.test(last);
    // Any other character (a lower-case k included) is reported as Characters.
    if (!shape) return "Characters";
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if (s.length < 2 || s.length > 9) return "Length";
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    const body = digitsOf(s.slice(0, -1)).reverse();
    let sum = 0;
    body.forEach((n, i) => {
        sum += n * (2 + (i % 6));
    });
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    const n = 11 - (sum % 11);
    const expected = n === 11 ? "0" : n === 10 ? "K" : String(n);
    // The computed character must equal the last character as given, else Checksum.
    return expected === last ? null : "Checksum";
}
// TESTS
test("checks short body and k or zero check", () => {
    expect(validate("1-9")).toEqual({ valid: true });
    expect(validate("100008-K")).toEqual({ valid: true });
    expect(validate("100002-0")).toEqual({ valid: true });
    expect(validate("100008-k")).toEqual({ valid: false, error: "Characters" });
    expect(validate("12.345.678-0")).toEqual({ valid: false, error: "Checksum" });
});

// ==== uruguay-cedula-de-identidad
function validateCompact(s: string): ErrorKind | null {
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    const e = checkDigits(s, [7, 8]);
    if (e) return e;
    // The body is everything but the last (check) digit.
    const body = digitsOf(s.slice(0, -1));
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    while (body.length < 7) body.unshift(0);
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    const check = (10 - (weightedSum(body, [2, 9, 8, 7, 6, 3, 4]) % 10)) % 10;
    // Compare with the last digit as given; a mismatch is Checksum.
    return check === number(s.slice(-1)) ? null : "Checksum";
}
// TESTS
test("checks six and seven digit bodies", () => {
    expect(validate("1.234.567-2")).toEqual({ valid: true });
    expect(validate("123.456-1")).toEqual({ valid: true });
    expect(validate("123.456-2")).toEqual({ valid: false, error: "Checksum" });
});

// ==== ecuador-cedula-de-identidad
function validateCompact(s: string): ErrorKind | null {
    // A cédula is exactly ten digits.
    const e = checkDigits(s, [10]);
    if (e) return e;
    const d = digitsOf(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    const province = field(s.slice(0, 2));
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province === 30) || (d[2] ?? 0) > 5) {
        return "Structure";
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    let sum = 0;
    d.slice(0, 9).forEach((n, i) => {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        const product = n * (i % 2 === 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    });
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - (sum % 10)) % 10 === d[9] ? null : "Checksum";
}
// TESTS
test("checks province abroad and person digit", () => {
    expect(validate("1710034065")).toEqual({ valid: true });
    expect(validate("3010034068")).toEqual({ valid: true });
    expect(validate("2510034065")).toEqual({ valid: false, error: "Structure" });
    expect(validate("1760034065")).toEqual({ valid: false, error: "Structure" });
    expect(validate("1710034066")).toEqual({ valid: false, error: "Checksum" });
});

// ==== argentina-codigo-unico-de-identificacion-laboral
function validateCompact(s: string): ErrorKind | null {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!["20", "23", "24", "27", "30", "33", "34"].includes(s.slice(0, 2))) return "Structure";
    const d = digitsOf(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    const n = 11 - (weightedSum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11);
    const check = n === 11 ? 0 : n;
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check !== 10 && check === d[10] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("2012345678")).toEqual({ valid: false, error: "Length" });
    expect(validate("00123456786")).toEqual({ valid: false, error: "Structure" });
    expect(validate("30123456786")).toEqual({ valid: false, error: "Checksum" });
});

// ==== mexico-clave-unica-de-registro-de-poblacion
function validateCompact(s: string): ErrorKind | null {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    const chars = [...s];
    if (chars.length === 0 || !chars.every((c) => /^[0-9A-Z]$/.test(c) || c === "Ñ")) {
        return "Characters";
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (chars.length !== 18) return "Length";
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if (s.includes("Ñ")) return "Structure";
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    const shape =
        isUpper(s.slice(0, 4)) &&
        isDigits(s.slice(4, 10)) &&
        ["H", "M", "X"].includes(s.charAt(10)) &&
        isUpper(s.slice(11, 16)) &&
        isUpperAlnum(s.slice(16, 17)) &&
        isDigits(s.slice(17, 18));
    // A character of the right kind in the wrong place is Structure.
    if (!shape) return "Structure";
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!isMonthDay(field(s.slice(6, 8)), field(s.slice(8, 10)))) return "Date";
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    const value = (c: number): number => {
        if (c >= 48 && c <= 57) return c - 48;
        if (c >= 65 && c <= 78) return c - 65 + 10;
        return c - 65 + 11;
    };
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    let sum = 0;
    for (let i = 0; i < 17; i++) sum += value(s.charCodeAt(i)) * (18 - i);
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - (sum % 10)) % 10 === s.charCodeAt(17) - 48 ? null : "Checksum";
}
function compact(value: string): string {
    // A CURP has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
test("covers worked cases", () => {
    expect(validate("GODE561231HDFRRN0")).toEqual({ valid: false, error: "Length" });
    expect(validate("0ODE561231HDFRRN00")).toEqual({ valid: false, error: "Structure" });
    expect(validate("GODE560231HDFRRN00")).toEqual({ valid: false, error: "Date" });
    expect(validate("AODE561231HDFRRN00")).toEqual({ valid: false, error: "Checksum" });
});

test("checks sex letter and enye", () => {
    expect(validate("GODE560229XDFRRN04")).toEqual({ valid: true });
    expect(validate("GODE561231\u00d1DFRRN00")).toEqual({ valid: false, error: "Structure" });
    expect(validate("GODE561231ZDFRRN00")).toEqual({ valid: false, error: "Structure" });
});

// ==== south-africa-identity-number
function validateCompact(s: string): ErrorKind | null {
    // A South African ID number is thirteen digits.
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!isMonthDay(field(s.slice(2, 4)), field(s.slice(4, 6)))) return "Date";
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] !== "0" && s[10] !== "1") return "Structure";
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("8001015009287")).toEqual({ valid: false, error: "Structure" });
});

// ==== singapore-national-registration-identity-card
function validateCompact(s: string): ErrorKind | null {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!isUpperAlnum(s)) return "Characters";
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.length !== 9) return "Length";
    const first = s.charAt(0);
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!["S", "T", "F", "G"].includes(first) || !isDigits(s.slice(1, 8)) || !isUpper(s.charAt(8))) {
        return "Structure";
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    const offset = first === "T" || first === "G" ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    const sum = weightedSum(digitsOf(s.slice(1, 8)), [2, 7, 6, 5, 4, 3, 2]) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const table = first === "S" || first === "T" ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table.charAt(sum % 11) === s.charAt(8) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("S1234567")).toEqual({ valid: false, error: "Length" });
    expect(validate("01234567D")).toEqual({ valid: false, error: "Structure" });
    expect(validate("F1234567D")).toEqual({ valid: false, error: "Checksum" });
});

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
function validateCompact(s: string): ErrorKind | null {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!isUpperAlnum(s)) return "Characters";
    // One letter and nine digits: ten characters.
    if (s.length !== 10) return "Length";
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!isUpper(s.charAt(0)) || !["1", "2", "8", "9"].includes(s.charAt(1)) || !isDigits(s.slice(1))) {
        return "Structure";
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    const code = Math.max(letters.indexOf(s.charAt(0)), 0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    const d = digitsOf(s.slice(1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    const sum =
        Math.floor(code / 10) + (code % 10) * 9 + weightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + (d[8] ?? 0);
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 === 0 ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0123456789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("B123456789")).toEqual({ valid: false, error: "Checksum" });
});

// ==== nihon-kojin-bango
function validateCompact(s: string): ErrorKind | null {
    // An Individual Number (My Number) is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    const sum = weightedSum(digitsOf(s.slice(0, 11)).reverse(), [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6]);
    const remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    const check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return check === number(s.slice(11)) ? null : "Checksum";
}
// TESTS
test("checks remainders zero and one", () => {
    expect(validate("1234 5678 9018")).toEqual({ valid: true });
    expect(validate("100000000080")).toEqual({ valid: true });
    expect(validate("100000000030")).toEqual({ valid: true });
    expect(validate("1234 5678 9019")).toEqual({ valid: false, error: "Checksum" });
});

// ==== zhongguo-jumin-shenfenzheng-haoma
function validateCompact(s: string): ErrorKind | null {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    const last = s.slice(-1);
    const shape = s.length > 0 && /^[0-9]*$/.test(s.slice(0, -1)) && /^[0-9X]$/.test(last);
    if (!shape) return "Characters";
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.length !== 18) return "Length";
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s.slice(6, 10)), field(s.slice(10, 12)), field(s.slice(12, 14)))) {
        return "Date";
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    const weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    const index = weightedSum(digitsOf(s.slice(0, 17)), weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432".charAt(index) === last ? null : "Checksum";
}
function compact(value: string): string {
    // The number has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
test("covers worked cases", () => {
    expect(validate("01010519491231002X")).toEqual({ valid: false, error: "Checksum" });
});

test("checks check x and leap years", () => {
    expect(validate("11010519491231002X")).toEqual({ valid: true });
    expect(validate("110105200002290021")).toEqual({ valid: true });
    expect(validate("11010519000229002X")).toEqual({ valid: false, error: "Date" });
    expect(validate("11010519491231002x")).toEqual({ valid: false, error: "Characters" });
    expect(validate("110105491231002")).toEqual({ valid: false, error: "Length" });
});

// ==== yisrael-teudat-zehut
function validateCompact(s: string): ErrorKind | null {
    // The full nine-digit form, including leading zeros, is required.
    const e = checkDigits(s, [9]);
    if (e) return e;
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    let total = 0;
    digitsOf(s).forEach((n, i) => {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        const product = n * (i % 2 === 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    });
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 === 0 ? null : "Checksum";
}
// TESTS
test("checks nine digits and luhn", () => {
    expect(validate("000000018")).toEqual({ valid: true });
    expect(validate("18")).toEqual({ valid: false, error: "Length" });
    expect(validate("000000019")).toEqual({ valid: false, error: "Checksum" });
});

// ==== iran-kod-e-melli
function validateCompact(s: string): ErrorKind | null {
    // A national code is ten digits (the first three identify the issuing office).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if ([...s].every((c) => c === s[0])) return "Structure";
    const d = digitsOf(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    const remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    const check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return check === d[9] ? null : "Checksum";
}
// TESTS
test("checks repeated digits and low remainders", () => {
    expect(validate("0499370899")).toEqual({ valid: true });
    expect(validate("0499370090")).toEqual({ valid: true });
    expect(validate("0499370041")).toEqual({ valid: true });
    expect(validate("1111111111")).toEqual({ valid: false, error: "Structure" });
    expect(validate("0499370890")).toEqual({ valid: false, error: "Checksum" });
});

// ==== al-imarat-raqm-al-huwiyah
function validateCompact(s: string): ErrorKind | null {
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    const e = checkDigits(s, [15]);
    if (e) return e;
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if (!s.startsWith("784")) return "Structure";
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("084198012345678")).toEqual({ valid: false, error: "Structure" });
    expect(validate("784098012345678")).toEqual({ valid: false, error: "Checksum" });
});

// ==== hong-kong-identity-card
function validateCompact(s: string): ErrorKind | null {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!isUpperAlnum(s)) return "Characters";
    // The number of leading letters: one for most cards, two for some later series.
    const letters = (/^[A-Z]*/.exec(s)?.[0] ?? "").length;
    const last = s.slice(-1);
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    const shape =
        letters >= 1 &&
        letters <= 2 &&
        s.length === letters + 7 &&
        isDigits(s.slice(letters, letters + 6)) &&
        /^[0-9A]$/.test(last);
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) return s.length >= 8 && s.length <= 9 ? "Structure" : "Length";
    // Letter values: A is 10 through Z at 35.
    const letter = (c: number): number => c - 65 + 10;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. The character at index
    // letters - 1 is the last letter.
    const values = [letters === 1 ? 36 : letter(s.charCodeAt(0)), letter(s.charCodeAt(letters - 1))];
    // Then the six digits, giving eight values in all.
    values.push(...digitsOf(s.slice(letters, letters + 6)));
    // The eight values are weighted 9 down to 2 from the left.
    const sum = weightedSum(values, [9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    const n = 11 - (sum % 11);
    const expected = n === 11 ? "0" : n === 10 ? "A" : String(n);
    // The computed character must equal the last character, else Checksum.
    return expected === last ? null : "Checksum";
}
function compact(value: string): string {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return stripSeparators(value).replace(/[()]/g, "");
}
// TESTS
test("checks one and two letter prefixes", () => {
    expect(validate("A123456(3)")).toEqual({ valid: true });
    expect(validate("AB123402(A)")).toEqual({ valid: true });
    expect(validate("A123404(0)")).toEqual({ valid: true });
    expect(validate("ABC12345(6)")).toEqual({ valid: false, error: "Structure" });
    expect(validate("A123456(B)")).toEqual({ valid: false, error: "Structure" });
    expect(validate("A123456(4)")).toEqual({ valid: false, error: "Checksum" });
});

// ==== prathet-thai-lek-prajam-tua-prachachon
function validateCompact(s: string): ErrorKind | null {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    const e = checkDigits(s, [13]);
    if (e) return e;
    const d = digitsOf(s);
    // The first twelve digits are weighted 13 down to 2 from the left.
    const sum = weightedSum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - (sum % 11)) % 10 === d[12] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0101700203514")).toEqual({ valid: false, error: "Checksum" });
});

// ==== australia-individual-healthcare-identifier
function validateCompact(s: string): ErrorKind | null {
    // An IHI is sixteen digits, in the same format as a card number.
    const e = checkDigits(s, [16]);
    if (e) return e;
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!s.startsWith("800360")) return "Structure";
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("800360876543210")).toEqual({ valid: false, error: "Length" });
    expect(validate("0003608765432109")).toEqual({ valid: false, error: "Structure" });
    expect(validate("8003600765432109")).toEqual({ valid: false, error: "Checksum" });
});

// ==== united-states-social-security-number
function validateCompact(s: string): ErrorKind | null {
    // An SSN is nine digits.
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digits 1-3 are the area number.
    const area = field(s.slice(0, 3));
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area === 0 || area === 666 || area >= 900 || s.slice(3, 5) === "00" || s.slice(5) === "0000") {
        return "Structure";
    }
    return null;
}
// TESTS
test("checks excluded area group and serial", () => {
    expect(validate("123-45-6789")).toEqual({ valid: true });
    expect(validate("000-45-6789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("666-45-6789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("900-45-6789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("123-00-6789")).toEqual({ valid: false, error: "Structure" });
    expect(validate("123-45-0000")).toEqual({ valid: false, error: "Structure" });
});

// ==== qazaqstan-zheke-saikestendiru-nomiri
function validateCompact(s: string): ErrorKind | null {
    // An IIN is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    const d = digitsOf(s);
    const centuryDigit = d[6] ?? 0;
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (centuryDigit < 1 || centuryDigit > 6) return "Structure";
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    const century = 1800 + Math.floor((centuryDigit - 1) / 2) * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!isCalendarDate(century + field(s.slice(0, 2)), field(s.slice(2, 4)), field(s.slice(4, 6)))) {
        return "Date";
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    let check = weightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check === 10) {
        check = weightedSum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check !== 10 && check === d[11] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("050101300016")).toEqual({ valid: false, error: "Checksum" });
});

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
function validateCompact(s: string): ErrorKind | null {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    const e = checkDigits(s, [10]);
    if (e) return e;
    // JavaScript numbers are signed, so the negative first weight needs no special type.
    const d = digitsOf(s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    const sum = weightedSum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7]);
    // A Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return (((sum % 11) + 11) % 11) % 10 === d[9] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("300632185")).toEqual({ valid: false, error: "Length" });
    expect(validate("0006321856")).toEqual({ valid: false, error: "Checksum" });
});

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
function validateCompact(s: string): ErrorKind | null {
    // Both the national ID and the iqama are ten digits.
    const e = checkDigits(s, [10]);
    if (e) return e;
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if (!s.startsWith("1") && !s.startsWith("2")) return "Structure";
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0000000008")).toEqual({ valid: false, error: "Structure" });
    expect(validate("2000000008")).toEqual({ valid: false, error: "Checksum" });
});

// ==== malaysia-kad-pengenalan
function validateCompact(s: string): ErrorKind | null {
    // A MyKad number is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return isMonthDay(field(s.slice(2, 4)), field(s.slice(4, 6))) ? null : "Date";
}
// TESTS
test("checks month day and leap day", () => {
    expect(validate("800101-14-5678")).toEqual({ valid: true });
    expect(validate("990229-14-5678")).toEqual({ valid: true });
    expect(validate("800230-14-5678")).toEqual({ valid: false, error: "Date" });
});

// ==== indonesia-nomor-induk-kependudukan
function validateCompact(s: string): ErrorKind | null {
    // A NIK is sixteen digits.
    const e = checkDigits(s, [16]);
    if (e) return e;
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.startsWith("00")) return "Structure";
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    let day = field(s.slice(6, 8));
    if (day > 40) day -= 40;
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return isMonthDay(field(s.slice(8, 10)), day) ? null : "Date";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0071014501800001")).toEqual({ valid: false, error: "Structure" });
});
