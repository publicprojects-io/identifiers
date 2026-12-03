// ==== nhs-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    const d = digitsOf(s);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    const remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    const check = remainder === 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if (check === 10 || check !== d[9]) return "Checksum";
    // All rules passed.
    return null;
}
// TESTS
test("checks modulus11 and unissued ten", () => {
    expect(validate("9434765080")).toEqual({ valid: true });
    expect(validate("9434765030")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("9434765918")).toEqual({ valid: false, error: "Checksum" });
});

// ==== alba-community-health-index
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly ten of them (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!isMonthDay(field(s.slice(2, 4)), field(s.slice(0, 2)))) return "Date";
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    const d = digitsOf(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    const remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 11 minus the remainder, with 11 written as 0.
    const check = remainder === 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check === 10 || check !== d[9]) return "Checksum";
    // Date and check digit are both valid.
    return null;
}
// TESTS
test("rejects wrong check and bad date", () => {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect(validate("0101801239")).toEqual({ valid: false, error: "Checksum" });
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect(validate("3201801238")).toEqual({ valid: false, error: "Date" });
    // Nine digits is one short of the required ten.
    expect(validate("010101001")).toEqual({ valid: false, error: "Length" });
});

// ==== belgique-numero-de-registre-national
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    const month = field(s.slice(2, 4));
    const day = field(s.slice(4, 6));
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if (month > 12 && !(month >= 20 && month <= 32) && !(month >= 40 && month <= 52)) {
        return "Date";
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31) return "Date";
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (field(s.slice(6, 9)) === 0) return "Structure";
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    const check = number(s.slice(9));
    const base = number(s.slice(0, 9));
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    const expected = (n: number): number => 97 - (n % 97);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if (check === expected(base) || check === expected(2_000_000_000 + base)) return null;
    return "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("20.01.01-001.37")).toEqual({ valid: true });
});

test("checks century bis months and serial", () => {
    expect(validate("00.01.01-001.05")).toEqual({ valid: true });
    expect(validate("85.27.30-033.71")).toEqual({ valid: true });
    expect(validate("85.47.30-033.17")).toEqual({ valid: true });
    expect(validate("85.00.00-001.38")).toEqual({ valid: true });
    expect(validate("85.13.01-001.00")).toEqual({ valid: false, error: "Date" });
    expect(validate("85.07.30-000.61")).toEqual({ valid: false, error: "Structure" });
    expect(validate("85.07.30-033.29")).toEqual({ valid: false, error: "Checksum" });
});

// ==== sverige-personnummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), ten or twelve of them (else Length).
    const e = checkDigits(s, [10, 12]);
    if (e) return e;
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    const ten = s.length === 12 ? s.slice(2) : s;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    const mm = field(ten.slice(2, 4));
    let dd = field(ten.slice(4, 6));
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) dd -= 60;
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    const dateOk =
        s.length === 12
            ? isCalendarDate(field(s.slice(0, 4)), mm, dd)
            : mm >= 1 && mm <= 12 && dd >= 1 && dd <= 31;
    // An impossible date is reported as Date.
    if (!dateOk) return "Date";
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return luhnValid(ten) ? null : "Checksum";
}
function compact(value: string): string {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    return stripSeparators(value).replaceAll("+", "");
}
// TESTS
test("checks plus coordination and leap years", () => {
    expect(validate("811218+9876")).toEqual({ valid: true });
    expect(validate("811278-9873")).toEqual({ valid: true });
    expect(validate("20000229-2399")).toEqual({ valid: true });
    expect(validate("19000229-2399")).toEqual({ valid: false, error: "Date" });
    expect(validate("19811218-9877")).toEqual({ valid: false, error: "Checksum" });
});

// ==== polska-pesel
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
    const d = digitsOf(s);
    // Positions 1-2 are the year within the century.
    const yy = field(s.slice(0, 2));
    // Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    const monthField = field(s.slice(2, 4));
    // Positions 5-6 are the day.
    const dd = field(s.slice(4, 6));
    // Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    // 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    // encode any century, so it is a Date error.
    let century: number;
    switch (Math.floor(monthField / 20)) {
        case 0:
            century = 1900;
            break;
        case 1:
            century = 2000;
            break;
        case 2:
            century = 2100;
            break;
        case 3:
            century = 2200;
            break;
        case 4:
            century = 1800;
            break;
        default:
            return "Date";
    }
    // With the century known, the real month is the remainder and the full date must exist
    // (leap years included); otherwise Date.
    if (!isCalendarDate(century + yy, monthField % 20, dd)) return "Date";
    // Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
    // weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
    const check = (10 - (weightedSum(d, [1, 3, 7, 9, 1, 3, 7, 9, 1, 3]) % 10)) % 10;
    // The eleventh digit must equal it; otherwise Checksum.
    return check === d[10] ? null : "Checksum";
}
// TESTS
test("checks century offsets and leap years", () => {
    expect(validate("99810100006")).toEqual({ valid: true });
    expect(validate("00222900009")).toEqual({ valid: true });
    expect(validate("00610100006")).toEqual({ valid: true });
    expect(validate("00422900009")).toEqual({ valid: false, error: "Date" });
    expect(validate("44051401358")).toEqual({ valid: false, error: "Checksum" });
});

// ==== schweiz-ahv-nummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!s.startsWith("756")) return "Structure";
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    const d = digitsOf(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    let sum = 0;
    d.slice(0, 12).forEach((n, i) => {
        sum += n * (i % 2 === 0 ? 1 : 3);
    });
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - (sum % 10)) % 10 === d[12] ? null : "Checksum";
}
// TESTS
test("checks country prefix and ean13", () => {
    expect(validate("756.9217.0706.00")).toEqual({ valid: true });
    expect(validate("755.9217.0769.85")).toEqual({ valid: false, error: "Structure" });
    expect(validate("756.9217.0769.84")).toEqual({ valid: false, error: "Checksum" });
});

// ==== france-numero-d-identification-au-repertoire
function validateCompact(s: string): ErrorKind | null {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (!/^[0-9AB]+$/.test(s)) return "Characters";
    // Thirteen-character body plus a two-digit key.
    if (s.length !== 15) return "Length";
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const department = s.slice(5, 7);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        !isDigits(s.slice(0, 5)) ||
        !(isDigits(department) || department === "2A" || department === "2B") ||
        !isDigits(s.slice(7))
    ) {
        return "Structure";
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    const body = s.slice(0, 13).replaceAll("2A", "19").replaceAll("2B", "18");
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    return 97 - modulo(body, 97) === number(s.slice(13)) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("A55081416802538")).toEqual({ valid: false, error: "Structure" });
    expect(validate("055081416802538")).toEqual({ valid: false, error: "Checksum" });
});

// ==== turkiye-tc-kimlik-numarasi
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Numbers are never issued with a leading zero (Structure).
    if (s.startsWith("0")) return "Structure";
    // Signed digit values, because the first check subtracts and can go negative (JavaScript
    // numbers are signed already).
    const d = digitsOf(s);
    const at = (i: number): number => d[i] ?? 0;
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    const odd = at(0) + at(2) + at(4) + at(6) + at(8);
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    const even = at(1) + at(3) + at(5) + at(7);
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // The Euclidean remainder keeps the result in 0..10 even when the difference is negative.
    if ((((odd * 7 - even) % 10) + 10) % 10 !== d[9]) return "Checksum";
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    const sum = d.slice(0, 10).reduce((a, b) => a + b, 0);
    return sum % 10 === d[10] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("00000000146")).toEqual({ valid: false, error: "Structure" });
    expect(validate("20000000146")).toEqual({ valid: false, error: "Checksum" });
});

// ==== bulgaria-edinen-grazhdanski-nomer
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly ten (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    const d = digitsOf(s);
    // Positions 1-2 are the year within the century.
    const yy = field(s.slice(0, 2));
    // Positions 3-4 are the month plus a century offset.
    const monthField = field(s.slice(2, 4));
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    let century: number;
    let month: number;
    if (monthField > 40) {
        century = 2000;
        month = monthField - 40;
    } else if (monthField > 20) {
        century = 1800;
        month = monthField - 20;
    } else {
        century = 1900;
        month = monthField;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!isCalendarDate(century + yy, month, field(s.slice(4, 6)))) return "Date";
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    const check = (weightedSum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11) % 10;
    // The tenth digit must match; otherwise Checksum.
    return check === d[9] ? null : "Checksum";
}
// TESTS
test("checks century months and remainder ten", () => {
    expect(validate("9921010012")).toEqual({ valid: true });
    expect(validate("0042290016")).toEqual({ valid: true });
    expect(validate("7501010010")).toEqual({ valid: true });
    expect(validate("0022290016")).toEqual({ valid: false, error: "Date" });
    expect(validate("7523169264")).toEqual({ valid: false, error: "Checksum" });
});

// ==== norge-fodselsnummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    const d = digitsOf(s);
    // Positions 1-2 are the day and 3-4 the month of birth.
    let day = field(s.slice(0, 2));
    let month = field(s.slice(2, 4));
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40) day -= 40;
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40) month -= 40;
    // Positions 5-6 are the year within the century.
    const yy = field(s.slice(4, 6));
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    const serial = field(s.slice(6, 9));
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    let century: number;
    if (serial < 500) century = 1900;
    else if (serial < 750 && yy >= 54) century = 1800;
    else if (serial >= 900 && yy >= 40) century = 1900;
    else if (yy < 40) century = 2000;
    else return "Date";
    // The resulting full date must exist, leap years included (else Date).
    if (!isCalendarDate(century + yy, month, day)) return "Date";
    // Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    // written as 0. A result of 10 is kept as 10 so it can be rejected below.
    const k = (weights: readonly number[]): number => {
        const n = 11 - (weightedSum(d, weights) % 11);
        return n === 11 ? 0 : n;
    };
    // The first check digit (position 10) covers the nine date and individual digits.
    const k1 = k([3, 7, 6, 1, 8, 9, 4, 5, 2]);
    // The second check digit (position 11) covers those nine plus the first check digit.
    const k2 = k([5, 4, 3, 2, 7, 6, 5, 4, 3, 2]);
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if (k1 === d[9] && k2 === d[10] && k1 !== 10 && k2 !== 10) return null;
    return "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("81010750160")).toEqual({ valid: false, error: "Date" });
    expect(validate("11010750160")).toEqual({ valid: false, error: "Checksum" });
});

// ==== eesti-isikukood
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    const d = digitsOf(s);
    const first = d[0] ?? 0;
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if (first < 1 || first > 8) return "Structure";
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    const century = 1800 + Math.floor((first - 1) / 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s.slice(1, 3)), field(s.slice(3, 5)), field(s.slice(5, 7)))) {
        return "Date";
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    return balticCheck(d) === d[10] ? null : "Checksum";
}
/**
 * The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
 * with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
 * second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
 */
function balticCheck(d: readonly number[]): number {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    let check = weightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (check === 10) {
        check = weightedSum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if (check === 10) check = 0;
    }
    // The resulting single digit, 0 to 9.
    return check;
}
// TESTS
test("checks two pass modulus11 and century", () => {
    expect(validate("50002290013")).toEqual({ valid: true });
    expect(validate("37605030064")).toEqual({ valid: true });
    expect(validate("30001010060")).toEqual({ valid: true });
    expect(validate("97605030299")).toEqual({ valid: false, error: "Structure" });
    expect(validate("10002290013")).toEqual({ valid: false, error: "Date" });
    expect(validate("37605030290")).toEqual({ valid: false, error: "Checksum" });
});

// ==== rodne-cislo
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    const e = checkDigits(s, [9, 10]);
    if (e) return e;
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    const yy = field(s.slice(0, 2));
    let month = field(s.slice(2, 4));
    const day = field(s.slice(4, 6));
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (s.length === 9 && yy >= 54) return "Structure";
    // Women have 50 added to the month; remove it.
    if (month > 50) month -= 50;
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if (month > 20) month -= 20;
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    const year = s.length === 10 && yy < 54 ? 2000 + yy : 1900 + yy;
    // The full date must exist in that year (else Date).
    if (!isCalendarDate(year, month, day)) return "Date";
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (s.length === 9) return null;
    // Positions 1-9 and the check digit in position 10.
    const first9 = number(s.slice(0, 9));
    const check = number(s.slice(9));
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (number(s) % 11 === 0 || (first9 % 11 === 10 && check === 0)) return null;
    return "Checksum";
}
// TESTS
test("checks nine digit overflow month and mod11", () => {
    expect(validate("530101/123")).toEqual({ valid: true });
    expect(validate("540101/123")).toEqual({ valid: false, error: "Structure" });
    expect(validate("047101/0012")).toEqual({ valid: true });
    expect(validate("800101/0040")).toEqual({ valid: true });
    expect(validate("010229/0016")).toEqual({ valid: false, error: "Date" });
    expect(validate("736028/5164")).toEqual({ valid: false, error: "Checksum" });
});

// ==== magyarorszag-taj-szam
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly nine (else Length).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digit values: d[0..8] the serial, d[8] the check digit.
    const d = digitsOf(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    return weightedSum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 === d[8] ? null : "Checksum";
}
// TESTS
test("checks alternating three seven weights", () => {
    expect(validate("111 111 110")).toEqual({ valid: true });
    expect(validate("123 456 788")).toEqual({ valid: true });
    expect(validate("111 111 111")).toEqual({ valid: false, error: "Checksum" });
});

// ==== rossiya-snils
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    const sum = weightedSum(digitsOf(s), [9, 8, 7, 6, 5, 4, 3, 2, 1]);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    let check: number;
    if (sum < 100) check = sum;
    else if (sum % 101 === 100) check = 0;
    else check = sum % 101;
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return check === number(s.slice(9)) ? null : "Checksum";
}
// TESTS
test("checks hundred and hundred one thresholds", () => {
    expect(validate("112-233-445 95")).toEqual({ valid: true });
    expect(validate("22222207800")).toEqual({ valid: true });
    expect(validate("22222207900")).toEqual({ valid: true });
    expect(validate("99999999093")).toEqual({ valid: true });
    expect(validate("22222207801")).toEqual({ valid: false, error: "Checksum" });
});

// ==== suomi-henkilotunnus
function validateCompact(s: string): ErrorKind | null {
    // Work on character codes so single positions can be matched directly.
    const b = (i: number): number => s.charCodeAt(i);
    const isDigitCode = (c: number): boolean => c >= 48 && c <= 57;
    const isUpperCode = (c: number): boolean => c >= 65 && c <= 90;
    // Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
    // sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
    // digits (individual number); position 11 a digit or upper-case check character.
    const shape =
        /^[\x00-\x7f]*$/.test(s) &&
        s.length === 11 &&
        isDigits(s.slice(0, 6)) &&
        /^[+\-A-FU-Y]$/.test(s.charAt(6)) &&
        isDigits(s.slice(7, 10)) &&
        (isDigitCode(b(10)) || isUpperCode(b(10)));
    // A string of the right length (in characters) has a wrong character somewhere, so it is
    // reported as Characters; any other length is Length.
    if (!shape) return [...s].length === 11 ? "Characters" : "Length";
    // The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    const sign = s.charAt(6);
    const century = sign === "+" ? 1800 : sign >= "A" && sign <= "F" ? 2000 : 1900;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s.slice(4, 6)), field(s.slice(2, 4)), field(s.slice(0, 2)))) {
        return "Date";
    }
    // Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    // even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
    const serial = field(s.slice(7, 10));
    if (serial < 2 || serial > 899) return "Structure";
    // The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
    // sign left out.
    const n = number(s.slice(0, 6) + s.slice(7, 10));
    // The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
    // are left out because they are easily confused with other characters.
    const table = "0123456789ABCDEFHJKLMNPRSTUVWXY";
    // The remainder modulo 31 picks the character (it is always below 31).
    const index = n % 31;
    // Position 11 must be that character; otherwise Checksum.
    return table.charAt(index) === s.charAt(10) ? null : "Checksum";
}
function compact(value: string): string {
    // Only spaces are removed: "-" and "+" are century signs and must stay in the value.
    return value.replaceAll(" ", "");
}
// TESTS
test("covers prose example", () => {
    expect(validate("311280-888Y")).toEqual({ valid: true });
});

test("checks century signs serial and leap year", () => {
    expect(validate("131052+308T")).toEqual({ valid: true });
    expect(validate("131052U308T")).toEqual({ valid: true });
    expect(validate("290200A002C")).toEqual({ valid: true });
    expect(validate("290200+002C")).toEqual({ valid: false, error: "Date" });
    expect(validate("131052-001B")).toEqual({ valid: false, error: "Structure" });
    expect(validate("131052-900T")).toEqual({ valid: false, error: "Structure" });
    expect(validate("131052-308A")).toEqual({ valid: false, error: "Checksum" });
});

// ==== italia-codice-fiscale
function validateCompact(s: string): ErrorKind | null {
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    const OMOCODIA = "LMNPQRSTUV";
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    const MONTHS = "ABCDEHLMPRST";
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    const ODD = [
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    ];
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Always sixteen characters (else Length).
    if (s.length !== 16) return "Length";
    // Single characters by position (always present: the length is sixteen).
    const b = (i: number): string => s.charAt(i);
    const isDigitChar = (c: string): boolean => c >= "0" && c <= "9";
    const isUpperChar = (c: string): boolean => c >= "A" && c <= "Z";
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    const numeric = (c: string): boolean => isDigitChar(c) || OMOCODIA.includes(c);
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    const shape =
        isUpper(s.slice(0, 6)) &&
        numeric(b(6)) &&
        numeric(b(7)) &&
        isUpperChar(b(8)) &&
        numeric(b(9)) &&
        numeric(b(10)) &&
        isUpperChar(b(11)) &&
        [...s.slice(12, 15)].every(numeric) &&
        isUpperChar(b(15));
    if (!shape) return "Structure";
    // Read a numeric position back as its digit, undoing any omocodia replacement.
    const digit = (c: string): number => {
        const i = OMOCODIA.indexOf(c);
        return i >= 0 ? i : c.charCodeAt(0) - 48;
    };
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    const month = MONTHS.indexOf(b(8));
    if (month < 0) return "Date";
    // Positions 10-11 are the day of birth.
    let day = digit(b(9)) * 10 + digit(b(10));
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) day -= 40;
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!isMonthDay(month + 1, day)) return "Date";
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    let sum = 0;
    for (let i = 0; i < 15; i++) {
        const c = b(i);
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        const value = isDigitChar(c) ? c.charCodeAt(0) - 48 : c.charCodeAt(0) - 65;
        sum += i % 2 === 0 ? (ODD[value] ?? 0) : value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return s.charCodeAt(15) - 65 === sum % 26 ? null : "Checksum";
}
function compact(value: string): string {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return value.replaceAll(" ", "");
}
// TESTS
test("covers worked cases", () => {
    expect(validate("RSSMRA62B25E205I")).toEqual({ valid: true });
    expect(validate("RSSMRA62B25E205Y")).toEqual({ valid: false, error: "Checksum" });
});

test("checks female day and omocodia", () => {
    expect(validate("RSSMRA85T50A562W")).toEqual({ valid: true });
    expect(validate("RSSMRA85T10A56NH")).toEqual({ valid: true });
    expect(validate("RSSMRA85G10A562S")).toEqual({ valid: false, error: "Date" });
    expect(validate("RSSMRA85B70A562S")).toEqual({ valid: false, error: "Date" });
    expect(validate("RSSMRA85T101562S")).toEqual({ valid: false, error: "Structure" });
});

// ==== portugal-numero-de-identificacao-fiscal
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly nine (else Length).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digit values: d[0..8] the number, d[8] the check digit.
    const d = digitsOf(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    const check = 11 - (weightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11);
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return (check >= 10 ? 0 : check) === d[8] ? null : "Checksum";
}
// TESTS
test("checks ten and eleven map to zero", () => {
    expect(validate("123456789")).toEqual({ valid: true });
    expect(validate("200000080")).toEqual({ valid: true });
    expect(validate("200000020")).toEqual({ valid: true });
    expect(validate("123456780")).toEqual({ valid: false, error: "Checksum" });
});

// ==== latvija-personas-kods
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (s.startsWith("32")) return null;
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    const d = digitsOf(s);
    const centuryDigit = d[6] ?? 0;
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (centuryDigit > 2) return "Structure";
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    const century = 1800 + centuryDigit * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s.slice(4, 6)), field(s.slice(2, 4)), field(s.slice(0, 2)))) {
        return "Date";
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; it is subtracted next.
    const sum = weightedSum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2]);
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the Euclidean remainder
    // is just safe.
    const check = ((((1101 - sum) % 11) + 11) % 11) % 10;
    // The eleventh digit must match; otherwise Checksum.
    return check === d[10] ? null : "Checksum";
}
// TESTS
test("checks modern prefix and legacy century", () => {
    expect(validate("32009999999")).toEqual({ valid: true });
    expect(validate("290200-20017")).toEqual({ valid: true });
    expect(validate("290200-00017")).toEqual({ valid: false, error: "Date" });
    expect(validate("161175-39997")).toEqual({ valid: false, error: "Structure" });
    expect(validate("161175-19998")).toEqual({ valid: false, error: "Checksum" });
});

// ==== lietuva-asmens-kodas
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    const d = digitsOf(s);
    const first = d[0] ?? 0;
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if (first < 1 || first > 6) return "Structure";
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    const century = 1800 + Math.floor((first - 1) / 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s.slice(1, 3)), field(s.slice(3, 5)), field(s.slice(5, 7)))) {
        return "Date";
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    let check = weightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check === 10) {
        check = weightedSum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If that is 10 as well, the check digit is 0.
        if (check === 10) check = 0;
    }
    // The eleventh digit must match; otherwise Checksum.
    return check === d[10] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("03309240064")).toEqual({ valid: false, error: "Structure" });
    expect(validate("33319240064")).toEqual({ valid: false, error: "Date" });
    expect(validate("13309240064")).toEqual({ valid: false, error: "Checksum" });
});

// ==== hrvatska-osobni-identifikacijski-broj
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
    // date or other meaning, so the check is the only rule.
    const d = digitsOf(s);
    // ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    // 10 (with 0 replaced by 10), then double modulo 11.
    let a = 10;
    for (const n of d.slice(0, 10)) {
        // Add the digit modulo 10.
        a = (a + n) % 10;
        // Use 10 instead of 0, so the doubling below never collapses to 0.
        if (a === 0) a = 10;
        // Double modulo 11.
        a = (a * 2) % 11;
    }
    // The check digit is 11 minus the final value, with 10 written as 0.
    const check = 11 - a === 10 ? 0 : 11 - a;
    // The eleventh digit must match; otherwise Checksum.
    return check === d[10] ? null : "Checksum";
}
// TESTS
test("checks iso7064 mod 11 10", () => {
    expect(validate("69435151530")).toEqual({ valid: true });
    expect(validate("10000000000")).toEqual({ valid: true });
    expect(validate("69435151531")).toEqual({ valid: false, error: "Checksum" });
});

// ==== slovenija-emso
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    const d = digitsOf(s);
    // Positions 5-7 are the last three digits of the year of birth.
    const yyy = field(s.slice(4, 7));
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    const year = yyy < 100 ? 2000 + yyy : 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!isCalendarDate(year, field(s.slice(2, 4)), field(s.slice(0, 2)))) return "Date";
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    const n = 11 - (weightedSum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11);
    const check = n === 11 ? 0 : n;
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    return check !== 10 && check === d[12] ? null : "Checksum";
}
// TESTS
test("checks millennium year and unissued ten", () => {
    expect(validate("2902000500004")).toEqual({ valid: true });
    expect(validate("0101006500030")).toEqual({ valid: true });
    expect(validate("0101006500090")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("2902900500004")).toEqual({ valid: false, error: "Date" });
});

// ==== romania-cod-numeric-personal
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    const d = digitsOf(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] === 0) return "Structure";
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    const county = field(s.slice(7, 9));
    if (!((county >= 1 && county <= 46) || county === 51 || county === 52)) return "Structure";
    // Positions 4-5 are the month and 6-7 the day of birth.
    const month = field(s.slice(3, 5));
    const day = field(s.slice(5, 7));
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    let century: number | null;
    switch (d[0]) {
        case 1:
        case 2:
            century = 1900;
            break;
        case 3:
        case 4:
            century = 1800;
            break;
        case 5:
        case 6:
            century = 2000;
            break;
        default:
            century = null;
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    const dateOk =
        century !== null
            ? isCalendarDate(century + field(s.slice(1, 3)), month, day)
            : isMonthDay(month, day);
    // An impossible date is reported as Date.
    if (!dateOk) return "Date";
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    const remainder = weightedSum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return (remainder === 10 ? 1 : remainder) === d[12] ? null : "Checksum";
}
// TESTS
test("checks counties foreigners and remainder ten", () => {
    expect(validate("5000229510010")).toEqual({ valid: true });
    expect(validate("7990229010012")).toEqual({ valid: true });
    expect(validate("1800101010041")).toEqual({ valid: true });
    expect(validate("0800101221144")).toEqual({ valid: false, error: "Structure" });
    expect(validate("1800101471144")).toEqual({ valid: false, error: "Structure" });
    expect(validate("3000229010010")).toEqual({ valid: false, error: "Date" });
    expect(validate("1800101221145")).toEqual({ valid: false, error: "Checksum" });
});

// ==== osterreich-sozialversicherungsnummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly ten (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    const d = digitsOf(s);
    // Serial numbers never start with 0 (Structure).
    if (d[0] === 0) return "Structure";
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!isMonthDay(field(s.slice(6, 8)), field(s.slice(4, 6)))) return "Date";
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    const remainder = weightedSum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    return remainder !== 10 && remainder === d[3] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0237010180")).toEqual({ valid: false, error: "Structure" });
});

// ==== island-kennitala
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly ten (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
    const d = digitsOf(s);
    // The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    // value is not used (Structure).
    let century: number;
    switch (d[9]) {
        case 8:
            century = 1800;
            break;
        case 9:
            century = 1900;
            break;
        case 0:
            century = 2000;
            break;
        default:
            return "Structure";
    }
    // Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    let day = field(s.slice(0, 2));
    // Remove the organisation offset to get the real day.
    if (day > 40) day -= 40;
    // Positions 5-6 year and 3-4 month; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s.slice(4, 6)), field(s.slice(2, 4)), day)) return "Date";
    // Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
    // remainder modulo 11, with 11 written as 0.
    const n = 11 - (weightedSum(d, [3, 2, 7, 6, 5, 4, 3, 2]) % 11);
    const check = n === 11 ? 0 : n;
    // A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
    return check !== 10 && check === d[8] ? null : "Checksum";
}
// TESTS
test("checks organisation day century and ten", () => {
    expect(validate("5201740019")).toEqual({ valid: true });
    expect(validate("2902000080")).toEqual({ valid: true });
    expect(validate("1201740709")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("1201743391")).toEqual({ valid: false, error: "Structure" });
    expect(validate("2902000088")).toEqual({ valid: false, error: "Date" });
});

// ==== deutschland-krankenversichertennummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Always ten characters (else Length).
    if (s.length !== 10) return "Length";
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (!isUpper(s.slice(0, 1)) || !isDigits(s.slice(1))) return "Structure";
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    const position = s.charCodeAt(0) - 65 + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    const digits = [Math.floor(position / 10), position % 10];
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digits.push(...digitsOf(s.slice(1, 9)));
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    let sum = 0;
    digits.forEach((n, i) => {
        const product = n * (i % 2 === 0 ? 1 : 2);
        sum += Math.floor(product / 10) + (product % 10);
    });
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return sum % 10 === s.charCodeAt(9) - 48 ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0123456780")).toEqual({ valid: false, error: "Structure" });
});

// ==== polska-numer-identyfikacji-podatkowej
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly ten (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    const d = digitsOf(s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    const remainder = weightedSum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return remainder !== 10 && remainder === d[9] ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("0234563218")).toEqual({ valid: false, error: "Checksum" });
});

// ==== united-kingdom-national-insurance-number
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.length !== 9) return "Length";
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    const firstOk = (c: string): boolean => c >= "A" && c <= "Z" && !"DFIQUV".includes(c);
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    const shape =
        firstOk(s.charAt(0)) &&
        firstOk(s.charAt(1)) &&
        s.charAt(1) !== "O" &&
        isDigits(s.slice(2, 8)) &&
        s.charAt(8) >= "A" &&
        s.charAt(8) <= "D";
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape || ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"].includes(s.slice(0, 2))) {
        return "Structure";
    }
    // There is no check digit, so the shape is all that can be verified.
    return null;
}
// TESTS
test("covers prose example", () => {
    expect(validate("AB123456A")).toEqual({ valid: true });
});

// ==== danmark-personnummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly ten (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Positions 5-6 are the year within the century.
    const yy = field(s.slice(4, 6));
    // Position 7, the first of the four serial digits, encodes the century.
    const d7 = field(s.slice(6, 7));
    // CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    // 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    let century: number;
    if (d7 <= 3) century = 1900;
    else if (d7 === 4 || d7 === 9) century = yy <= 36 ? 2000 : 1900;
    else century = yy <= 57 ? 2000 : 1800;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
    // (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    // no checksum is enforced.
    return isCalendarDate(century + yy, field(s.slice(2, 4)), field(s.slice(0, 2))) ? null : "Date";
}
// TESTS
test("checks seventh digit century matrix", () => {
    expect(validate("290200-4000")).toEqual({ valid: true });
    expect(validate("290200-0000")).toEqual({ valid: false, error: "Date" });
    expect(validate("290258-5000")).toEqual({ valid: false, error: "Date" });
    expect(validate("290240-9000")).toEqual({ valid: true });
});

// ==== espana-codigo-de-identificacion-fiscal
function validateCompact(s: string): ErrorKind | null {
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Eight digits plus one letter: nine characters (else Length).
    if (s.length !== 9) return "Length";
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!isDigits(s.slice(0, 8)) || !isUpper(s.slice(8, 9))) return "Structure";
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    const table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23).
    const index = number(s.slice(0, 8)) % 23;
    // Position 9 must be that letter; otherwise Checksum.
    return table.charAt(index) === s.charAt(8) ? null : "Checksum";
}
// TESTS
test("covers worked cases", () => {
    expect(validate("99111222J")).toEqual({ valid: true });
    expect(validate("99111222M")).toEqual({ valid: false, error: "Checksum" });
});

// ==== nederland-burgerservice-nummer
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly nine (else Length).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digit values (JavaScript numbers are signed, as the last digit has a negative weight).
    const d = digitsOf(s);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    const sum = weightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2, -1]);
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    return sum % 11 === 0 && sum !== 0 ? null : "Checksum";
}
// TESTS
test("checks elfproef and rejects all zeros", () => {
    expect(validate("111222333")).toEqual({ valid: true });
    expect(validate("000000000")).toEqual({ valid: false, error: "Checksum" });
    expect(validate("111222334")).toEqual({ valid: false, error: "Checksum" });
});

// ==== luxembourg-matricule
function validateCompact(s: string): ErrorKind | null {
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!isCalendarDate(field(s.slice(0, 4)), field(s.slice(4, 6)), field(s.slice(6, 8)))) {
        return "Date";
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    const luhn = luhnValid(s.slice(0, 12));
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    const verhoeff = verhoeffValid(s.slice(0, 11) + s.slice(12));
    // Both check digits must hold; either failing is Checksum.
    return luhn && verhoeff ? null : "Checksum";
}
// TESTS
test("rejects each check digit", () => {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    expect(validate("1893120105742")).toEqual({ valid: false, error: "Checksum" });
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect(validate("1893120105733")).toEqual({ valid: false, error: "Checksum" });
    // Month 13 does not exist, so the date rule fires before either check digit.
    expect(validate("1893130105732")).toEqual({ valid: false, error: "Date" });
});

test("covers worked cases", () => {
    expect(validate("189312010573")).toEqual({ valid: false, error: "Length" });
});
