// ==== mongol-registriin-dugaar
function validateCompact(s) {
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    const LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    /** @type {(c: string) => boolean} */
    const letter = (c) => c.length === 1 && LETTERS.includes(c);
    /** @type {(c: string) => boolean} */
    const digit = (c) => c.length === 1 && c >= "0" && c <= "9";
    // Split into code points, as Rust's chars do (a lone surrogate stays one element).
    const chars = [...s];
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if (chars.length === 0 || !chars.every((c) => digit(c) || letter(c))) return "Characters";
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (chars.length !== 10) return "Length";
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if (!(letter(chars[0] ?? "") && letter(chars[1] ?? "") && chars.slice(2).every(digit))) return "Structure";
    // The eight digits, now ASCII, so code-unit positions are character positions.
    const d = chars.slice(2).join("");
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    let month = field(d.slice(2, 4));
    let year;
    if (month > 20) {
        year = 2000 + field(d.slice(0, 2));
        month -= 20;
    } else {
        year = 1900 + field(d.slice(0, 2));
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    return isCalendarDate(year, month, field(d.slice(4, 6))) ? null : "Date";
}
// TESTS
test("covers worked cases", () => {
    assert.deepEqual(validate("УБ9001011"), { valid: false, error: "Length" });
    assert.deepEqual(validate("У190010112"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("УБ90130112"), { valid: false, error: "Date" });
    assert.deepEqual(validate("ӨҮ02270934"), { valid: true });
    assert.deepEqual(validate("уб90010112"), { valid: false, error: "Characters" });
    assert.deepEqual(validate("UB90010112"), { valid: false, error: "Characters" });
});
