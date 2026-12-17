// ==== italia-codice-fiscale
function validateCompact(s) {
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
    /** @type {(i: number) => string} */
    const b = (i) => s.charAt(i);
    /** @type {(c: string) => boolean} */
    const isDigitChar = (c) => c >= "0" && c <= "9";
    /** @type {(c: string) => boolean} */
    const isUpperChar = (c) => c >= "A" && c <= "Z";
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    /** @type {(c: string) => boolean} */
    const numeric = (c) => isDigitChar(c) || OMOCODIA.includes(c);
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
    /** @type {(c: string) => number} */
    const digit = (c) => {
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
function compact(value) {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return value.replaceAll(" ", "");
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("RSSMRA62B25E205I"), { valid: true });
    assert.deepEqual(validate("RSSMRA62B25E205Y"), { valid: false, error: "Checksum" });
});

test("checks female day and omocodia", () => {
    assert.deepEqual(validate("RSSMRA85T50A562W"), { valid: true });
    assert.deepEqual(validate("RSSMRA85T10A56NH"), { valid: true });
    assert.deepEqual(validate("RSSMRA85G10A562S"), { valid: false, error: "Date" });
    assert.deepEqual(validate("RSSMRA85B70A562S"), { valid: false, error: "Date" });
    assert.deepEqual(validate("RSSMRA85T101562S"), { valid: false, error: "Structure" });
});
