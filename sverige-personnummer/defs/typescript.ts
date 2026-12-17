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
