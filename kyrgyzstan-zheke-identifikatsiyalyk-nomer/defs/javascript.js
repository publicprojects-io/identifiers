// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
function validateCompact(s) {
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
    assert.deepEqual(validate("2150119901001"), { valid: false, error: "Length" });
    assert.deepEqual(validate("01501199010012"), { valid: false, error: "Structure" });
    assert.deepEqual(validate("23002199010012"), { valid: false, error: "Date" });
    assert.deepEqual(validate("12902200050011"), { valid: true });
});
