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
