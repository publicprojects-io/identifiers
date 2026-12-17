// ==== mongol-registriin-dugaar
/// The longest compact form a valid value can have: two two-byte letters and eight digits.
const max_compact_length: usize = 12;

// The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү. Every one of
// them is two bytes in UTF-8, so the table is read in steps of two bytes.
const mongol_letters = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";

/// True when the two bytes are the UTF-8 encoding of one of the Mongolian letters.
fn isMongolLetter(a: u8, b: u8) bool {
    var i: usize = 0;
    while (i + 1 < mongol_letters.len) : (i += 2) {
        if (mongol_letters[i] == a and mongol_letters[i + 1] == b) return true;
    }
    return false;
}

fn validateCompact(s: []const u8) ?ErrorKind {
    // Walk the characters: an ASCII digit is one byte and a Mongolian letter two. Any other
    // character, and any byte that is not valid UTF-8, is neither, so it fails here. The kind
    // of the first ten characters is kept (true for a letter) and all are counted.
    var kinds: [10]bool = undefined;
    var count: usize = 0;
    var i: usize = 0;
    while (i < s.len) {
        var is_letter = false;
        if (isAsciiDigit(s[i])) {
            i += 1;
        } else if (i + 1 < s.len and isMongolLetter(s[i], s[i + 1])) {
            is_letter = true;
            i += 2;
        } else {
            // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear;
            // anything else is Characters.
            return .characters;
        }
        if (count < kinds.len) kinds[count] = is_letter;
        count += 1;
    }
    // An empty value fails the character test too.
    if (count == 0) return .characters;
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (count != 10) return .length;
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    for (kinds, 0..) |k, j| {
        if (k != (j < 2)) return .structure;
    }
    // The eight digits, now ASCII, so byte positions are character positions.
    const d = s[4..];
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    const m = field(d[2..4]);
    const year = if (m > 20) 2000 + field(d[0..2]) else 1900 + field(d[0..2]);
    const month = if (m > 20) m - 20 else m;
    // The birth date must be a real day, else Date. The control digit is not checked.
    if (isCalendarDate(year, month, field(d[4..6]))) return null;
    return .date;
}
// TESTS
test "covers_worked_cases" {
    try expect("УБ9001011", .length);
    try expect("У190010112", .structure);
    try expect("УБ90130112", .date);
    try expect("ӨҮ02270934", null);
    try expect("уб90010112", .characters);
    try expect("UB90010112", .characters);
}
